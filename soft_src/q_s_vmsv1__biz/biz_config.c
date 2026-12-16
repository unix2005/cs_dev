/**
 * @file biz_config.c
 * @brief biz 服务配置加载：XML（q_xcfg）-> g_bcfg
 *
 * 全部运行期配置均来自 biz_conf.xml（根节点 <config> 下 <biz> 段），
 * 缺失的节点沿用 biz_cfg_defaults() 写入的内置默认值。
 */
#include "srv_biz.h"

static q_log_level_t parse_log_level(const char *s)
{
    if (!s || !*s)
        return Q_LOG_INFO;
    if (strcmp(s, "trace") == 0)
        return Q_LOG_TRACE;
    if (strcmp(s, "debug") == 0)
        return Q_LOG_DEBUG;
    if (strcmp(s, "info") == 0)
        return Q_LOG_INFO;
    if (strcmp(s, "warn") == 0)
        return Q_LOG_WARN;
    if (strcmp(s, "error") == 0)
        return Q_LOG_ERROR;
    return Q_LOG_INFO;
}

/* q_xcfg_get_int 返回 int；无符号配置项遇到负数时回退默认值，避免转成巨大 uint32_t */
static uint32_t cfg_u32(q_xcfg_ctx_t *xc, const char *key, uint32_t def)
{
    int v = q_xcfg_get_int(xc, key, (int)def);
    return v < 0 ? def : (uint32_t)v;
}

void biz_cfg_defaults(void)
{
    memset(&g_bcfg, 0, sizeof(g_bcfg));
    g_bcfg.port            = BIZ_PORT_DEF;
    g_bcfg.backlog         = BIZ_BACKLOG_DEF;
    g_bcfg.nworkers        = BIZ_NWORKERS_DEF;
    g_bcfg.poll_ms         = BIZ_POLL_MS_DEF;
    g_bcfg.io_timeout_sec  = BIZ_IO_TIMEOUT_SEC;
    g_bcfg.require_token   = 1;
    /* 统计基线（桩数据） */
    g_bcfg.total           = BIZ_TOTAL_DEF;
    g_bcfg.online          = BIZ_ONLINE_DEF;
    g_bcfg.offline         = BIZ_OFFLINE_DEF;
    g_bcfg.excluded        = BIZ_EXCLUDED_DEF;
    g_bcfg.alarm_unhandled = BIZ_ALARM_UNHANDLED_DEF;
    /* M3：车辆/组织桩数据规模与分页上限 */
    g_bcfg.vehicle_total   = BIZ_VTOTAL_DEF;
    g_bcfg.vehicle_online  = BIZ_VONLINE_DEF;
    g_bcfg.page_limit_max  = BIZ_PAGE_LIMIT_MAX;
    /* 通用 HTTP/HTTPS 网关透传 */
    (void)snprintf(g_bcfg.http_gateway, sizeof(g_bcfg.http_gateway), "%s", BIZ_HTTP_GATEWAY_DEF);
    g_bcfg.http_timeout_sec = BIZ_HTTP_TIMEOUT_DEF;
    (void)snprintf(g_bcfg.http_allow_prefix, sizeof(g_bcfg.http_allow_prefix), "%s", BIZ_HTTP_ALLOW_PREFIX_DEF);
    g_bcfg.http_tls_verify = 1;
    g_bcfg.log_level       = (int)Q_LOG_INFO;
    g_bcfg.log_console     = 1;
    g_bcfg.log_max_size    = 10u * 1024u * 1024u;
    g_bcfg.log_file[0]     = '\0';   /* 默认仅控制台；避免 /var/log 权限问题 */
}

int biz_load_config(const char *path)
{
    q_xcfg_ctx_t *xc = q_xcfg_init(path);
    char *v;
    int   max_size;

    if (!xc)
    {
        fprintf(stderr, "[biz] 配置文件打开失败: %s（回退默认值）\n", path ? path : "(null)");
        return -1;
    }

    /* ===== 监听与运行参数 ===== */
    g_bcfg.port           = q_xcfg_get_int(xc, "config.biz.port", g_bcfg.port);
    g_bcfg.backlog        = q_xcfg_get_int(xc, "config.biz.backlog", g_bcfg.backlog);
    g_bcfg.nworkers       = q_xcfg_get_int(xc, "config.biz.nworkers", g_bcfg.nworkers);
    g_bcfg.poll_ms        = q_xcfg_get_int(xc, "config.biz.poll_timeout_ms", g_bcfg.poll_ms);
    g_bcfg.io_timeout_sec = q_xcfg_get_int(xc, "config.biz.io_timeout_sec", g_bcfg.io_timeout_sec);

    g_bcfg.require_token = q_xcfg_get_bool(xc, "config.biz.require_token", true) ? 1 : 0;

    /* ===== 统计基线 / 桩数据规模（可选，缺省沿用内置默认值） ===== */
    g_bcfg.total           = cfg_u32(xc, "config.biz.total", g_bcfg.total);
    g_bcfg.online          = cfg_u32(xc, "config.biz.online", g_bcfg.online);
    g_bcfg.offline         = cfg_u32(xc, "config.biz.offline", g_bcfg.offline);
    g_bcfg.excluded        = cfg_u32(xc, "config.biz.excluded", g_bcfg.excluded);
    g_bcfg.alarm_unhandled = cfg_u32(xc, "config.biz.alarm_unhandled", g_bcfg.alarm_unhandled);
    g_bcfg.vehicle_total   = cfg_u32(xc, "config.biz.vehicle_total", g_bcfg.vehicle_total);
    g_bcfg.vehicle_online  = cfg_u32(xc, "config.biz.vehicle_online", g_bcfg.vehicle_online);
    g_bcfg.page_limit_max  = cfg_u32(xc, "config.biz.page_limit_max", g_bcfg.page_limit_max);

    /* ===== 通用 HTTP/HTTPS 网关透传 ===== */
    v = q_xcfg_get_string(xc, "config.biz.http_gateway", g_bcfg.http_gateway);
    if (v) { (void)snprintf(g_bcfg.http_gateway, sizeof(g_bcfg.http_gateway), "%s", v); free(v); }

    g_bcfg.http_timeout_sec = q_xcfg_get_int(xc, "config.biz.http_timeout_sec", g_bcfg.http_timeout_sec);

    v = q_xcfg_get_string(xc, "config.biz.http_allow_prefix", g_bcfg.http_allow_prefix);
    if (v) { (void)snprintf(g_bcfg.http_allow_prefix, sizeof(g_bcfg.http_allow_prefix), "%s", v); free(v); }

    g_bcfg.http_tls_verify = q_xcfg_get_bool(xc, "config.biz.http_tls_verify", true) ? 1 : 0;

    /* ===== 日志 ===== */
    v = q_xcfg_get_string(xc, "config.biz.log_file", g_bcfg.log_file);
    if (v) { (void)snprintf(g_bcfg.log_file, sizeof(g_bcfg.log_file), "%s", v); free(v); }

    v = q_xcfg_get_string(xc, "config.biz.log_level", "info");
    if (v) { g_bcfg.log_level = (int)parse_log_level(v); free(v); }

    g_bcfg.log_console = q_xcfg_get_bool(xc, "config.biz.log_console", true) ? 1 : 0;

    max_size = q_xcfg_get_int(xc, "config.biz.log_max_size", (int)g_bcfg.log_max_size);
    if (max_size >= 0)
        g_bcfg.log_max_size = (uint64_t)max_size;

    q_xcfg_destroy(xc);
    return 0;
}
