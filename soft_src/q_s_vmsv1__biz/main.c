/**
 * @file main.c
 * @brief 业务微服务（q_service_biz）入口：配置加载 -> 监听 -> reactor 事件循环
 *
 * M2：bizd 的 ep_biz(9003) 下游桩服务，支撑 客户端 -> netd -> bizd -> biz 全链路联调。
 *
 * 用法：
 *   q_service_biz [-c <配置文件>] [-h]
 *   配置文件优先级: 启动参数 -c > 环境变量 GTKVMS_BIZ_CONF > 默认值 /etc/gtkvms/biz_conf.xml
 *   全部运行期配置（监听端口/线程/桩数据/HTTP 网关/日志等）均来自 XML 配置文件，
 *   节点说明见同目录 biz_conf.xml；配置文件打开失败时回退内置默认值。
 */
#include "srv_biz.h"

biz_cfg_t      g_bcfg;   /* 全局配置（srv_biz.h 声明 extern） */
struct biz_ctx g_biz;    /* 全局运行期对象 */

static void usage(const char *argv0)
{
    fprintf(stderr, "用法: %s [-c <配置文件>] [-h]\n", argv0);
    fprintf(stderr, "  配置文件优先级: -c  >  $%s  >  %s\n", BIZ_CONF_ENV, BIZ_CONF_DEF);
}

int main(int argc, char *argv[])
{
    const char *conf_path = NULL;
    struct daemon_harden_cfg hc;
    int   i, rc = 1;

    for (i = 1; i < argc; i++)
    {
        if (strcmp(argv[i], "-h") == 0 || strcmp(argv[i], "--help") == 0)
        {
            usage(argv[0]);
            return 0;
        }
        else if (strcmp(argv[i], "-c") == 0 && i + 1 < argc)
        {
            conf_path = argv[++i];
        }
        else
        {
            usage(argv[0]);
            return 1;
        }
    }
    if (!conf_path)
    {
        conf_path = getenv(BIZ_CONF_ENV);
        if (!conf_path || !*conf_path)
            conf_path = BIZ_CONF_DEF;
    }

    biz_cfg_defaults();
    (void)biz_load_config(conf_path);

    memset(&g_biz, 0, sizeof(g_biz));
    g_biz.listen_fd = (q_fd_t)-1;

    g_biz.log = q_log_open(g_bcfg.log_file[0] ? g_bcfg.log_file : NULL,
                           (q_log_level_t)g_bcfg.log_level, g_bcfg.log_max_size);
    if (!g_biz.log)
    {
        fprintf(stderr, "[biz] 日志初始化失败\n");
        return 1;
    }
    q_log_set_console(g_biz.log, g_bcfg.log_console);

    if (daemon_install_signal_handlers() != 0)
        QLOG_WARN(g_biz.log, "信号处理器安装失败（将无法优雅退出）");

    QLOG_INFO(g_biz.log, "biz 启动 (conf=%s, pid=%d, port=%d, workers=%d,  单页上限 %u, 校验token=%d, HTTP网关=%s, 路径白名单=%s, TLS校验=%d)",
              conf_path, (int)getpid(), g_bcfg.port, g_bcfg.nworkers,             
              g_bcfg.page_limit_max, g_bcfg.require_token,
              g_bcfg.http_gateway, g_bcfg.http_allow_prefix, g_bcfg.http_tls_verify);

    /*
     * reactor 创建失败时，q_reactor_add 会自动回退到 poll(2)，
     * 但 q_reactor_run 会直接退出，因此这里不必检查 reactor 创建结果。
     */
    g_biz.reactor = q_reactor_create();
    if (!g_biz.reactor) { QLOG_FATAL(g_biz.log, "reactor 创建失败"); goto out_log; }

    /*
     * 线程池创建失败时，q_tpool_create 会自动回退到 pthread_create，
     * 但 q_tpool_dispatch 会直接退出，因此这里不必检查线程池创建结果。
     */
    g_biz.pool = q_tpool_create(g_bcfg.nworkers, BIZ_BACKLOG_DEF * 16);
    if (!g_biz.pool) { QLOG_FATAL(g_biz.log, "线程池创建失败"); goto out_reactor; }

    /*
     * 监听失败时，q_net_bind_listen 会自动回退到 bind(2)/listen(2)，
     * 但 q_reactor_add 会直接退出，因此这里不必检查监听结果。
     */
    if (q_net_bind_listen(g_bcfg.port, g_bcfg.backlog, &g_biz.listen_fd) != 0)
    { QLOG_FATAL(g_biz.log, "监听 TCP %d 失败", g_bcfg.port); goto out_pool; }

    /*
     *  biz_on_accept 处理函数中，会调用 biz_on_accept_cb 处理新连接，
     *  因此这里不必检查 q_reactor_add 结果。
     */
    if (q_reactor_add(g_biz.reactor, g_biz.listen_fd, EPOLLIN, biz_on_accept, &g_biz) != 0)
    { QLOG_FATAL(g_biz.log, "监听 fd 注册 reactor 失败"); goto out_fd; }

    /* 降权：测试服务不做 chroot/降权；无专用 seccomp profile，暂不装沙箱 */
    memset(&hc, 0, sizeof(hc));
    hc.chroot_dir      = NULL;
    hc.drop_uid        = -1;
    hc.seccomp_profile = 0;
    if (daemon_harden(&hc) != 0)
    { QLOG_FATAL(g_biz.log, "降权生效失败"); goto out_fd; }

    QLOG_INFO(g_biz.log, "进入事件循环");
    while (!daemon_should_stop())
        (void)q_reactor_run(g_biz.reactor, g_bcfg.poll_ms);

    QLOG_INFO(g_biz.log, "biz 退出");
    rc = 0;

out_fd:
    if (g_biz.listen_fd != (q_fd_t)-1)
        q_net_close(g_biz.listen_fd);
out_pool:
    if (g_biz.pool)
        q_tpool_destroy(g_biz.pool);
out_reactor:
    if (g_biz.reactor)
        q_reactor_destroy(g_biz.reactor);
out_log:
    if (g_biz.log)
        q_log_close(g_biz.log);
    return rc;
}
