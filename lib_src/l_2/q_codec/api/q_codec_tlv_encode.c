/**
 * @file q_codec_tlv_encode.c
 * @brief q_codec_tlv_encode —— TLV 编码（tag 2B + len 4B，均为网络序）
 */
#include "headers.h"
#include "q_codec.h"

int q_codec_tlv_encode(uint8_t *out, size_t outcap, uint16_t tag,
                       const uint8_t *val, uint32_t vlen, size_t *outlen)
{
    size_t need = (size_t)Q_CODEC_TLV_HDR_LEN + (size_t)vlen;
    if (!out || !outlen || outcap < need || (vlen > 0u && !val))
        return -1;

    uint8_t *p = out;
    uint16_t t = htons(tag);  memcpy(p, &t, 2); p += 2;
    uint32_t l = htonl(vlen); memcpy(p, &l, 4); p += 4;
    if (vlen > 0u)
        memcpy(p, val, vlen);
    *outlen = need;
    return 0;
}
