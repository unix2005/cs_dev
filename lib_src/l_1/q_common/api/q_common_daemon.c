/**
 * @file q_common_daemon.c
 * @brief 进程后台化：POSIX double-fork + setsid + 关闭继承 fd + 重定向 stdio。
 * @note  必须在 main() 早期、创建 socket / 线程 / 日志文件之前调用。
 *        调用成功后，父进程已 _exit(0)，只有后台子进程继续执行后续代码。
 */
#include "headers.h"
#include "q_common.h"

int daemon_background(void)
{
#ifdef Q_SYS_WINDOWS
    /* Windows 没有 fork/setsid：不要伪装成功，应注册为系统服务由 SCM 启动。 */
    fprintf(stderr, "[daemon] Windows 不支持 POSIX 后台化，请使用系统服务方式启动\n");
    return -1;
#else
    pid_t pid;
    long max_fd;
    int fd;
    int i;

    /* 第一次 fork：父进程立刻退出，启动它的 shell 立即拿到控制权 */
    pid = fork();
    if (pid < 0)
        return -1;
    if (pid > 0)
        _exit(0);

    /* 脱离控制终端和原进程组，成为新会话组长 */
    if (setsid() < 0)
        return -1;

    /* 第二次 fork：确保进程不会重新获得控制终端 */
    pid = fork();
    if (pid < 0)
        return -1;
    if (pid > 0)
        _exit(0);

    (void)signal(SIGHUP, SIG_IGN);
    (void)chdir("/");
    umask(0);

    /* 关闭从父进程继承的文件描述符；上限收口避免 sysconf 返回极大值时空转 */
    max_fd = sysconf(_SC_OPEN_MAX);
    if (max_fd < 0)
        max_fd = 1024;
    if (max_fd > 4096)
        max_fd = 4096;
    for (i = (int)max_fd - 1; i >= 0; --i)
        (void)close(i);

    /* 标准输入输出挂到 /dev/null，避免后台进程持有终端或管道 */
    fd = open("/dev/null", O_RDWR);
    if (fd >= 0)
    {
        (void)dup2(fd, STDIN_FILENO);
        (void)dup2(fd, STDOUT_FILENO);
        (void)dup2(fd, STDERR_FILENO);
        if (fd > STDERR_FILENO)
            (void)close(fd);
    }

    return 0;
#endif /* !Q_SYS_WINDOWS */
}
