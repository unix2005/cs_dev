/**
 * @file q_codec_tlv_decode.c
 * @brief q_codec_tlv_decode —— TLV 解码单条
 */
#include "headers.h"
#include "q_codec.h"

int q_codec_tlv_decode(const uint8_t *buf, size_t buflen, uint16_t *tag,
                       const uint8_t **val, uint32_t *vlen, size_t *consumed)
{
    if (!buf || buflen < (size_t)Q_CODEC_TLV_HDR_LEN ||
        !tag || !val || !vlen || !consumed)
        return -1;

    const uint8_t *p = buf;
    uint16_t t = 0u;
    uint32_t l = 0u;
    memcpy(&t, p, 2); t = ntohs(t); p += 2;
    memcpy(&l, p, 4); l = ntohl(l); p += 4;
    if ((size_t)l > buflen - (size_t)Q_CODEC_TLV_HDR_LEN)
        return -1;
    *tag = t;
    *vlen = l;
    *val = p;
    *consumed = (size_t)Q_CODEC_TLV_HDR_LEN + (size_t)l;
    return 0;
}
