#ifndef _BIZ_DICT_H_
#define _BIZ_DICT_H_

#include "srv_biz.h"

#ifdef __cplusplus
extern "C" {
#endif

/*
 * dict 透传：把 bizd 转来的 params.biz_param
 *   {"method":"GET|POST|PUT|DELETE","path":"/api/dict/...","body":{...}}
 * 转成一次 HTTP/1.1 请求发到 g_bcfg.dict_gateway（nginx），
 * 返回 dict-service 原始信封 cJSON：{"code":0,"data":{...}}。
 *
 * 调用方拿到的 cJSON  owns 内存，用 cJSON_Delete 释放；
 * 失败返回 NULL，并尽量把原因写进 *err_msg（调用方 free）。
 *
 * 安全约束：method 白名单、path 必须 /api/dict 开头且不含空白/点段，
 * 客户端不能借这条通道访问网关上的任意路径。
 */
cJSON *biz_dict_call(const cJSON *params, char **err_msg);

#ifdef __cplusplus
}
#endif

#endif /* _BIZ_DICT_H_ */
