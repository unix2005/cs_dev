/**
 * @file biz_http_proxy.c
 * @brief biz 服务通用网关适配器：bizd JSON -> HTTP/1.1 或 HTTPS -> 后端服务网关
 *
 * 通用服务调用通道：
 *   - 路径前缀由 g_bcfg.http_allow_prefix 白名单控制（默认 /api，覆盖网关全部业务接口）；
 *   - 同时支持 http:// 与 https://（TLS 用 Tongsuo/libssl，证书链 + 主机名校验）；
 *   - 网关地址仍只来自服务端配置，客户端只能传相对路径（SSRF 防线）；
 *   - 后端响应原样透传；非 JSON 响应包成 {"code":<http status>,"msg":..,"data":null}。
 *
 * bizd 协议不需要改动：method/path/body 都装在 BIZ_PARAM(0x0202) 的 JSON 文本里。
 */
#include "biz_http_proxy.h"

#include <ctype.h>
#include <errno.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>

#include <openssl/err.h>
#include <openssl/ssl.h>

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#define BIZ_SOCK_CLOSE  closesocket
#else
#include <arpa/inet.h>
#include <fcntl.h>
#include <netdb.h>
#include <netinet/in.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>
#define BIZ_SOCK_CLOSE  close
#endif

/* 原始 HTTP 响应读取上限：与 IPC/下游帧上限对齐（4MiB+余量），
   最终业务 JSON 仍须 <= Q_IPC_TLV_MAX - 余量（见下方 413 守卫）。 */
#define BIZ_HTTP_BODY_MAX   Q_IPC_MAXMSG
#define BIZ_HTTP_PAYLOAD_MAX (Q_IPC_TLV_MAX - 4096u)
#define BIZ_ALLOW_TOKEN_MAX 256u

typedef struct
{
    int     fd;
    SSL    *ssl;
    int     use_tls;
} biz_http_conn_t;

/* ------------------------------ 小工具 ------------------------------ */

/* err_msg 必须指向 NULL 或本函数分配过的堆指针（free 后重分配）。 */
static void set_err(char **err_msg, const char *fmt, ...)
{
    va_list ap;
    char tmp[512];

    if (!err_msg) return;
    va_start(ap, fmt);
    (void)vsnprintf(tmp, sizeof(tmp), fmt, ap);
    va_end(ap);

    free(*err_msg);
    *err_msg = NULL;
    *err_msg = (char *)malloc(strlen(tmp) + 1u);
    if (*err_msg) strcpy(*err_msg, tmp);
}

static int ci_equal(const char *a, const char *b)
{
    while (*a && *b)
    {
        if (tolower((unsigned char)*a) != tolower((unsigned char)*b)) return 0;
        a++; b++;
    }
    return *a == *b;
}

static const char *ci_find(const char *hay, size_t n, const char *needle)
{
    size_t nl = strlen(needle), i;
    if (nl == 0u || n < nl) return NULL;
    for (i = 0u; i + nl <= n; i++)
    {
        size_t k;
        for (k = 0u; k < nl; k++)
            if (tolower((unsigned char)hay[i + k]) != tolower((unsigned char)needle[k])) break;
        if (k == nl) return hay + i;
    }
    return NULL;
}

/* http://host[:port] 或 https://host[:port]；端口缺省 80/443。 */
static int parse_gateway(const char *url, char *host, size_t hostcap, int *port, int *use_tls)
{
    const char *p = url;
    const char *s;
    size_t n;

    if (!p || !*p) return -1;
    if (strncmp(p, "http://", 7) == 0)       { p += 7; *use_tls = 0; *port = 80; }
    else if (strncmp(p, "https://", 8) == 0) { p += 8; *use_tls = 1; *port = 443; }
    else return -2;   /* 只允许显式 scheme，避免误把 host 当 URL */
    if (!*p) return -1;

    s = p;
    while (*p && *p != ':' && *p != '/') p++;
    n = (size_t)(p - s);
    if (n == 0u || n >= hostcap) return -1;
    memcpy(host, s, n);
    host[n] = '\0';

    if (*p == ':')
    {
        const char *ds = ++p;
        int v = 0;
        if (!isdigit((unsigned char)*p)) return -1;
        while (isdigit((unsigned char)*p))
        {
            v = v * 10 + (*p - '0');
            if (v > 65535) return -1;
            p++;
        }
        if (p == ds) return -1;
        *port = v;
    }
    return 0;
}

/* 拒绝控制字符、反斜杠、空串、.. 点段；必须是绝对路径。 */
static int safe_path(const char *path)
{
    const char *p;
    if (!path || path[0] != '/') return 0;
    for (p = path; *p; p++)
    {
        unsigned char c = (unsigned char)*p;
        if (c <= 0x20 || c == 0x7f || c == '\\') return 0;
        if (c == '.' && p[1] == '.') return 0;
    }
    return 1;
}

/* 前缀白名单：逗号/分号分隔，如 "/api" 或 "/api/vehicle,/api/org"。 */
static int path_allowed(const char *path, const char *allowlist)
{
    char token[BIZ_ALLOW_TOKEN_MAX];
    const char *p = allowlist;

    if (!allowlist || !*allowlist) return 0;
    while (*p)
    {
        const char *s = p;
        size_t n, a, b;

        while (*p && *p != ',' && *p != ';') p++;
        n = (size_t)(p - s);
        while (*p == ',' || *p == ';') p++;
        if (n == 0u || n >= sizeof(token)) continue;

        memcpy(token, s, n);
        token[n] = '\0';
        a = 0u;
        while (a < n && isspace((unsigned char)token[a])) a++;
        b = n;
        while (b > a && isspace((unsigned char)token[b - 1u])) b--;
        n = b - a;
        if (n == 0u) continue;

        if (strncmp(path, token + a, n) == 0 &&
            (path[n] == '\0' || path[n] == '/' || path[n] == '?'))
            return 1;
    }
    return 0;
}

static int send_all(int fd, const char *buf, size_t len)
{
    while (len > 0u)
    {
        int n = send(fd, buf, (int)len, 0);
        if (n <= 0) return -1;
        buf += n;
        len -= (size_t)n;
    }
    return 0;
}

#ifndef _WIN32
/* connect 超时：8 个 worker 不能被一个无响应的网关挂死。 */
static int connect_timeout(int fd, const struct sockaddr *sa, socklen_t salen, int sec)
{
    int flags = fcntl(fd, F_GETFL, 0);
    int rc, err = 0;
    socklen_t elen = (socklen_t)sizeof(err);
    struct timeval tv;
    fd_set wset;

    if (flags < 0) return -1;
    (void)fcntl(fd, F_SETFL, flags | O_NONBLOCK);
    rc = connect(fd, sa, salen);
    if (rc < 0 && errno == EINPROGRESS)
    {
        FD_ZERO(&wset);
        FD_SET(fd, &wset);
        tv.tv_sec = sec > 0 ? sec : 5;
        tv.tv_usec = 0;
        rc = select(fd + 1, NULL, &wset, NULL, &tv);
        if (rc > 0)
            (void)getsockopt(fd, SOL_SOCKET, SO_ERROR, &err, &elen);
        else
        {
            (void)fcntl(fd, F_SETFL, flags);
            return -1;
        }
    }
    (void)fcntl(fd, F_SETFL, flags);
    if (err != 0) { errno = err; return -1; }
    return rc;
}
#else
#define connect_timeout(fd, sa, salen, sec)  connect((fd), (sa), (salen))
#endif

static pthread_mutex_t g_ssl_mu = PTHREAD_MUTEX_INITIALIZER;
static SSL_CTX        *g_ssl_ctx = NULL;

static SSL_CTX *get_ssl_ctx(int verify)
{
    (void)pthread_mutex_lock(&g_ssl_mu);
    if (!g_ssl_ctx)
    {
        g_ssl_ctx = SSL_CTX_new(TLS_client_method());
        if (g_ssl_ctx)
        {
            SSL_CTX_set_default_verify_paths(g_ssl_ctx);
            SSL_CTX_set_verify(g_ssl_ctx,
                               verify ? SSL_VERIFY_PEER : SSL_VERIFY_NONE, NULL);
        }
    }
    (void)pthread_mutex_unlock(&g_ssl_mu);
    return g_ssl_ctx;
}

static int conn_send(biz_http_conn_t *c, const char *buf, size_t len)
{
    if (!c->ssl) return send_all(c->fd, buf, len);
    while (len > 0u)
    {
        int n = SSL_write(c->ssl, buf, (int)len);
        if (n <= 0) return -1;
        buf += n;
        len -= (size_t)n;
    }
    return 0;
}

static char *conn_recv_all(biz_http_conn_t *c, size_t *out_len)
{
    size_t cap = 8192u, len = 0u;
    char *buf = (char *)malloc(cap);
    if (!buf) return NULL;

    for (;;)
    {
        int n;
        if (len + 1u >= cap)
        {
            size_t ncap = cap * 2u;
            char *nb;
            if (ncap > BIZ_HTTP_BODY_MAX)
                ncap = BIZ_HTTP_BODY_MAX;
            if (ncap <= cap)
                break;
            nb = (char *)realloc(buf, ncap);
            if (!nb) break;
            buf = nb;
            cap = ncap;
        }
        if (c->ssl)
        {
            n = SSL_read(c->ssl, buf + len, (int)(cap - len - 1u));
            if (n == 0) break;
            if (n < 0)
            {
                int e = SSL_get_error(c->ssl, n);
                if (e == SSL_ERROR_WANT_READ || e == SSL_ERROR_WANT_WRITE) continue;
                free(buf);
                return NULL;
            }
        }
        else
        {
            n = recv(c->fd, buf + len, (int)(cap - len - 1u), 0);
            if (n == 0) break;
            if (n < 0) { free(buf); return NULL; }
        }
        len += (size_t)n;
    }
    buf[len] = '\0';
    *out_len = len;
    return buf;
}

/* nginx 默认 Content-Length；若遇 chunked 也接住，避免整包 JSON 被截断。 */
static char *decode_chunked(const char *body, size_t len, size_t *out_len)
{
    size_t pos = 0u, used = 0u, cap = len + 1u;
    char *out = (char *)malloc(cap);
    if (!out) return NULL;

    while (pos < len)
    {
        size_t line_end = pos, chunk;
        const char *p = body + pos;
        while (line_end < len && body[line_end] != '\r') line_end++;
        if (line_end >= len) break;

        chunk = (size_t)strtoul(p, NULL, 16);
        pos = line_end + 2u;
        if (chunk == 0u) break;
        if (chunk > len - pos) break;
        if (used + chunk >= cap) break;
        memcpy(out + used, body + pos, chunk);
        used += chunk;
        pos += chunk + 2u;
    }
    out[used] = '\0';
    *out_len = used;
    return out;
}

static cJSON *build_error(int code, const char *msg)
{
    cJSON *root = cJSON_CreateObject();
    if (!root) return NULL;
    cJSON_AddNumberToObject(root, "code", (double)code);
    cJSON_AddStringToObject(root, "msg", msg ? msg : "gateway error");
    cJSON_AddItemToObject(root, "data", cJSON_CreateNull());
    return root;
}

/* ------------------------------ 主流程 ------------------------------ */

cJSON *biz_http_proxy_call(const cJSON *params, char **err_msg)
{
    const cJSON *pj;
    cJSON *body_json = NULL;
    const char *method = NULL, *path = NULL;
    char *body_text = NULL, *request = NULL, *host = NULL, *all = NULL, *payload = NULL;
    char *chunk = NULL;
    cJSON *parsed = NULL;
    char hbuf[128];
    int port = 80, status = 0, need_chunked = 0;
    size_t bodylen = 0u, headlen = 0u, payload_len = 0u, request_len = 0u;
    struct addrinfo hints, *ai = NULL, *cur;
    biz_http_conn_t conn;

    memset(&conn, 0, sizeof(conn));
    conn.fd = -1;
    if (err_msg) *err_msg = NULL;
    if (!params || !cJSON_IsObject(params))
    {
        set_err(err_msg, "missing params");
        return NULL;
    }

    /* biz_param 是 bizd 从 TLV 0x0202 转出的 JSON 文本 */
    pj = cJSON_GetObjectItem(params, "biz_param");
    if (!pj || !cJSON_IsString(pj) || !pj->valuestring)
    {
        set_err(err_msg, "missing biz_param");
        return NULL;
    }
    body_json = cJSON_Parse(pj->valuestring);
    if (!body_json || !cJSON_IsObject(body_json))
    {
        cJSON_Delete(body_json);
        set_err(err_msg, "invalid biz_param JSON");
        return NULL;
    }

    {
        const cJSON *m = cJSON_GetObjectItem(body_json, "method");
        const cJSON *p = cJSON_GetObjectItem(body_json, "path");
        const cJSON *b = cJSON_GetObjectItem(body_json, "body");
        if (!m || !cJSON_IsString(m) || !m->valuestring ||
            !p || !cJSON_IsString(p) || !p->valuestring)
        {
            set_err(err_msg, "biz_param needs method and path");
            goto done;
        }
        if (ci_equal(m->valuestring, "GET")) method = "GET";
        else if (ci_equal(m->valuestring, "POST")) method = "POST";
        else if (ci_equal(m->valuestring, "PUT")) method = "PUT";
        else if (ci_equal(m->valuestring, "DELETE")) method = "DELETE";
        else { set_err(err_msg, "method not allowed: %s", m->valuestring); goto done; }

        path = p->valuestring;
        if (!safe_path(path)) { set_err(err_msg, "invalid path: %s", path); goto done; }
        if (!path_allowed(path, g_bcfg.http_allow_prefix))
        {
            set_err(err_msg, "path not allowed by biz_conf http_allow_prefix: %s", path);
            goto done;
        }
        if (b && !cJSON_IsNull(b))
        {
            body_text = cJSON_PrintUnformatted(b);
            if (!body_text) { set_err(err_msg, "serialize body failed"); goto done; }
        }
    }

    if (parse_gateway(g_bcfg.http_gateway, hbuf, sizeof(hbuf), &port, &conn.use_tls) != 0)
    {
        set_err(err_msg, "invalid biz_conf http_gateway: %s", g_bcfg.http_gateway);
        goto done;
    }
    host = hbuf;

    request_len = strlen(method) + strlen(path) + 512u + (body_text ? strlen(body_text) : 0u);
    request = (char *)malloc(request_len);
    if (!request) { set_err(err_msg, "out of memory"); goto done; }
    if (body_text)
    {
        (void)snprintf(request, request_len,
                       "%s %s HTTP/1.1\r\nHost: %s:%d\r\nConnection: close\r\n"
                       "Accept: application/json\r\nContent-Type: application/json\r\n"
                       "Content-Length: %u\r\n\r\n%s",
                       method, path, host, port, (unsigned)strlen(body_text), body_text);
    }
    else
    {
        (void)snprintf(request, request_len,
                       "%s %s HTTP/1.1\r\nHost: %s:%d\r\nConnection: close\r\n"
                       "Accept: application/json\r\n\r\n",
                       method, path, host, port);
    }

    memset(&hints, 0, sizeof(hints));
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_STREAM;
    {
        char portstr[16];
        (void)snprintf(portstr, sizeof(portstr), "%d", port);
        if (getaddrinfo(host, portstr, &hints, &ai) != 0 || !ai)
        {
            set_err(err_msg, "resolve gateway failed: %s", host);
            goto done;
        }
    }
    for (cur = ai; cur; cur = cur->ai_next)
    {
        conn.fd = (int)socket(cur->ai_family, cur->ai_socktype, cur->ai_protocol);
        if (conn.fd < 0) continue;
        if (connect_timeout(conn.fd, cur->ai_addr, (socklen_t)cur->ai_addrlen,
                            g_bcfg.http_timeout_sec) == 0) break;
        BIZ_SOCK_CLOSE(conn.fd);
        conn.fd = -1;
    }
    if (conn.fd < 0)
    {
        set_err(err_msg, "connect gateway failed: %s:%d", host, port);
        goto done;
    }
    {
        struct timeval tv;
        tv.tv_sec = g_bcfg.http_timeout_sec > 0 ? g_bcfg.http_timeout_sec : 5;
        tv.tv_usec = 0;
        (void)setsockopt(conn.fd, SOL_SOCKET, SO_RCVTIMEO, (const char *)&tv, sizeof(tv));
        (void)setsockopt(conn.fd, SOL_SOCKET, SO_SNDTIMEO, (const char *)&tv, sizeof(tv));
    }

    if (conn.use_tls)
    {
        SSL_CTX *ctx = get_ssl_ctx(g_bcfg.http_tls_verify);
        if (!ctx) { set_err(err_msg, "TLS context init failed"); goto done; }
        conn.ssl = SSL_new(ctx);
        if (!conn.ssl) { set_err(err_msg, "SSL_new failed"); goto done; }
        if (SSL_set_fd(conn.ssl, conn.fd) != 1 ||
            SSL_set1_host(conn.ssl, host) != 1 ||
            SSL_connect(conn.ssl) != 1)
        {
            unsigned long e = ERR_get_error();
            char detail[256] = "";
            if (e) ERR_error_string_n(e, detail, sizeof(detail));
            set_err(err_msg, "TLS handshake failed: %s", detail[0] ? detail : "unknown");
            goto done;
        }
    }

    if (conn_send(&conn, request, strlen(request)) != 0)
    {
        set_err(err_msg, "send to gateway failed");
        goto done;
    }
    all = conn_recv_all(&conn, &bodylen);
    if (!all)
    {
        set_err(err_msg, "read gateway response failed");
        goto done;
    }

    {
        const char *sp = strchr(all, ' ');
        status = (sp && isdigit((unsigned char)sp[1])) ? atoi(sp + 1) : 502;
    }
    {
        const char *sep = strstr(all, "\r\n\r\n");
        if (!sep) { set_err(err_msg, "malformed HTTP response"); goto done; }
        headlen = (size_t)(sep - all) + 4u;
        payload = all + headlen;
        payload_len = bodylen - headlen;
    }
    need_chunked = ci_find(all, headlen, "transfer-encoding:") != NULL &&
                   ci_find(all, headlen, "chunked") != NULL;
    if (need_chunked)
    {
        chunk = decode_chunked(payload, payload_len, &payload_len);
        if (!chunk) { set_err(err_msg, "decode chunked failed"); goto done; }
        payload = chunk;
    }

    /* bizd 的 BODY TLV 上限 4MiB（Q_IPC_TLV_MAX），biz 帧上限 4MiB+余量。
       超限时明确报错，让客户端缩小查询范围，绝不静默截断 JSON。 */
    if (payload_len > BIZ_HTTP_PAYLOAD_MAX)
    {
        parsed = build_error(413, "gateway response exceeds biz TLV limit; narrow the query");
        goto done;
    }

    parsed = cJSON_Parse(payload);
    if (!parsed || !cJSON_IsObject(parsed) || !cJSON_GetObjectItem(parsed, "code"))
    {
        char preview[256];
        size_t n = payload_len < sizeof(preview) - 1u ? payload_len : sizeof(preview) - 1u;
        memcpy(preview, payload, n);
        preview[n] = '\0';
        cJSON_Delete(parsed);
        parsed = build_error(status, preview[0] ? preview : "invalid gateway response");
        if (!parsed) set_err(err_msg, "build error response failed");
        goto done;
    }

done:
    if (conn.ssl) { (void)SSL_shutdown(conn.ssl); SSL_free(conn.ssl); }
    if (conn.fd >= 0) BIZ_SOCK_CLOSE(conn.fd);
    if (ai) freeaddrinfo(ai);
    cJSON_Delete(body_json);
    free(body_text);
    free(request);
    free(all);
    free(chunk);
    return parsed;
}
