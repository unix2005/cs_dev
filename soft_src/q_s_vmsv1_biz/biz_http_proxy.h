#ifndef _BIZ_HTTP_PROXY_H_
#define _BIZ_HTTP_PROXY_H_

#include "srv_biz.h"

#ifdef __cplusplus
extern "C" {
#endif

/*
 * 通用 HTTP/HTTPS 网关适配器：
 *   把 bizd 转来的 params.biz_param
 *     {"method":"GET|POST|PUT|DELETE","path":"/api/xxx?...","body":{...}}
 *   转成一次 HTTP/1.1（或 HTTPS）请求发到 g_bcfg.http_gateway，
 *   返回后端透传信封 cJSON：{"code":0,"data":{...}}。
 *
 * 后端必须是 qboot 风格 JSON 信封；非 JSON 响应会被包成
 * {"code":<http status>,"msg":"<body preview>","data":null}，保证客户端解析路径唯一。
 *
 * 调用方拥有返回的 cJSON，用 cJSON_Delete 释放；失败返回 NULL，
 * 原因写入 *err_msg（由本函数 malloc，调用方 free）。
 *
 * 安全约束：
 *   - method 白名单（GET/POST/PUT/DELETE）
 *   - path 必须命中 g_bcfg.http_allow_prefix 中的某个前缀
 *   - 拒绝控制字符 / 反斜杠 / ".." 点段
 *   - 网关地址只来自服务端配置，客户端不能传 URL（防 SSRF）
 *   - HTTPS 时做证书链与主机名校验；biz_conf.xml 的 http_tls_verify=0 可关闭（仅内网自签调试）
 */
cJSON *biz_http_proxy_call(const cJSON *params, char **err_msg);

#ifdef __cplusplus
}
#endif

#endif /* _BIZ_HTTP_PROXY_H_ */
