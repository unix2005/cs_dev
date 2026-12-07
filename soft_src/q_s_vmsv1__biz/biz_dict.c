/**
 * @file biz_dict.c
 * @brief biz 服务的 dict 透传：bizd JSON -> HTTP/1.1 -> nginx(/api/dict) -> dict-service
 *
 * 设计要点：
 *   1. 客户端只传【相对路径】，网关地址固定在 biz 服务端（BIZ_DICT_GATEWAY），
 *      不让客户端把任意 URL 塞进来（SSRF 防线）。
 *   2. method 白名单 + path 前缀/字符校验，防止请求走私。
 *   3. 返回 dict-service 的原始信封 {"code":..,"data":..}，
 *      上层 biz_handler 原样塞进 data，客户端用同一套信封解析器解包。
 *   4. 不依赖 curl / libhttp：就是一个带超时的阻塞 socket，连接用完即关。
 */
#include "biz_dict.h"

#include <ctype.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#define BIZ_SOCK_CLOSE  closesocket
#else
#include <arpa/inet.h>
#include <netdb.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>
#define BIZ_SOCK_CLOSE  close
#endif

#define DICT_HTTP_MAX       (1024u * 1024u)
#define DICT_REQ_HEAD_MAX   4096u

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

/* http://host[:port] —— 只支持 http；网关在本机/内网，https 由 nginx 外侧终结。 */
static int parse_gateway(const char *url, char *host, size_t hostcap, int *port)
{
    const char *p = url;
    const char *s;
    size_t n;

    if (!p || !*p) return -1;
    if (strncmp(p, "http://", 7) == 0) p += 7;
    else if (strncmp(p, "https://", 8) == 0) return -2;
    if (!*p) return -1;

    s = p;
    while (*p && *p != ':' && *p != '/') p++;
    n = (size_t)(p - s);
    if (n == 0u || n >= hostcap) return -1;
    memcpy(host, s, n);
    host[n] = '\0';

    *port = 80;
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

/* 拒绝控制字符、反斜杠、空串、.. 点段；只要 /api/dict 前缀。 */
static int safe_path(const char *path)
{
    const char *p;
    if (!path || strncmp(path, "/api/dict", 9) != 0) return 0;
    if (path[9] != '\0' && path[9] != '/') return 0;
    for (p = path; *p; p++)
    {
        unsigned char c = (unsigned char)*p;
        if (c <= 0x20 || c == 0x7f || c == '\\') return 0;
        if (c == '.' && p[1] == '.') return 0;
    }
    return 1;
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

static char *recv_all(int fd, size_t *out_len)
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
            if (ncap > DICT_HTTP_MAX) break;
            nb = (char *)realloc(buf, ncap);
            if (!nb) break;
            buf = nb;
            cap = ncap;
        }
        n = recv(fd, buf + len, (int)(cap - len - 1u), 0);
        if (n == 0) break;          /* Connection: close → 对端结束即读满 */
        if (n < 0) { free(buf); return NULL; }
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
        pos = line_end + 2u;                 /* 跳过 \r\n */
        if (chunk == 0u) break;
        if (chunk > len - pos) break;
        if (used + chunk >= cap) break;
        memcpy(out + used, body + pos, chunk);
        used += chunk;
        pos += chunk + 2u;                   /* 跳过尾部 \r\n */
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
    cJSON_AddStringToObject(root, "msg", msg ? msg : "dict gateway error");
    cJSON_AddItemToObject(root, "data", cJSON_CreateNull());
    return root;
}

/* ------------------------------ 主流程 ------------------------------ */

cJSON *biz_dict_call(const cJSON *params, char **err_msg)
{
    const cJSON *pj;
    cJSON *body_json = NULL;
    const char *method = NULL, *path = NULL;
    char *body_text = NULL, *request = NULL, *host = NULL, *all = NULL, *payload = NULL;
    char *chunk = NULL;
    cJSON *parsed = NULL;
    char hbuf[128];
    int port = 80, fd = -1, status = 0, need_chunked = 0;
    size_t bodylen = 0u, headlen = 0u, payload_len = 0u, request_len = 0u;
    struct addrinfo hints, *ai = NULL, *cur;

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
        if (!safe_path(path))
        {
            set_err(err_msg, "path rejected: %s", path);
            goto done;
        }
        if (b && !cJSON_IsNull(b))
        {
            body_text = cJSON_PrintUnformatted(b);
            if (!body_text) { set_err(err_msg, "serialize body failed"); goto done; }
        }
    }

    if (parse_gateway(g_bcfg.dict_gateway, hbuf, sizeof(hbuf), &port) != 0)
    {
        set_err(err_msg, "invalid BIZ_DICT_GATEWAY: %s", g_bcfg.dict_gateway);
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
        fd = (int)socket(cur->ai_family, cur->ai_socktype, cur->ai_protocol);
        if (fd < 0) continue;
        if (connect(fd, cur->ai_addr, (int)cur->ai_addrlen) == 0) break;
        BIZ_SOCK_CLOSE(fd);
        fd = -1;
    }
    if (fd < 0)
    {
        set_err(err_msg, "connect gateway failed: %s:%d", host, port);
        goto done;
    }
    {
        struct timeval tv;
        tv.tv_sec = g_bcfg.dict_timeout_sec > 0 ? g_bcfg.dict_timeout_sec : 5;
        tv.tv_usec = 0;
        (void)setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, (const char *)&tv, sizeof(tv));
        (void)setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, (const char *)&tv, sizeof(tv));
    }
    if (send_all(fd, request, strlen(request)) != 0)
    {
        set_err(err_msg, "send to gateway failed");
        goto done;
    }
    all = recv_all(fd, &bodylen);
    if (!all)
    {
        set_err(err_msg, "read gateway response failed");
        goto done;
    }

    /* 状态行：HTTP/1.1 200 OK */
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

    parsed = cJSON_Parse(payload);
    if (!parsed || !cJSON_IsObject(parsed) || !cJSON_GetObjectItem(parsed, "code"))
    {
        char preview[256];
        size_t n = payload_len < sizeof(preview) - 1u ? payload_len : sizeof(preview) - 1u;
        memcpy(preview, payload, n);
        preview[n] = '\0';
        cJSON_Delete(parsed);
        parsed = build_error(status, preview[0] ? preview : "invalid dict-service response");
        if (!parsed) set_err(err_msg, "build error response failed");
        goto done;   /* 非 JSON 也**照常返回**给客户端，让它显示具体错误 */
    }

done:
    if (fd >= 0) BIZ_SOCK_CLOSE(fd);
    if (ai) freeaddrinfo(ai);
    cJSON_Delete(body_json);
    free(body_text);
    free(request);
    free(all);
    free(chunk);
    return parsed;
}
