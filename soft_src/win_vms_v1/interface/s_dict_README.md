# dict-service

基于 qboot 的字典服务，直接读写 Oracle `DB_VMSADM.S_DICT`。

## 接口

### 1. 地址说明

| 场景 | Base URL |
|---|---|
| 服务直连 | `http://<服务IP>:8085` |
| 经 nginx 网关 | `http://<网关IP>:8080/api/dict` |

网关路由映射：

```text
/api/dict/types         -> /dict/types
/api/dict/search        -> /dict/search
/api/dict/1000          -> /dict/1000
/api/dict/array/fetch   -> /dict/array/fetch
/api/dict/batch/query   -> /dict/batch/query
/api/dict/batch/insert  -> /dict/batch/insert
/api/dict/batch         -> /dict/batch  (PUT / DELETE)
```

`/health` 是内置健康检查，只在服务直连地址上提供；网关没有映射它。

### 2. 接口清单

| 方法 | 服务路径 | 网关路径 | 说明 |
|---|---|---|---|
| GET | `/health` | 不映射 | 存活检查 |
| GET | `/dict/types` | `/api/dict/types` | 字典类型去重列表 |
| GET | `/dict/search` | `/api/dict/search` | 分页条件查询，`size` 最大 200 |
| GET | `/dict/:id` | `/api/dict/:id` | 按 `ID_NO` 查询单条 |
| POST | `/dict` | `/api/dict` | 新建单条 |
| PUT | `/dict/:id` | `/api/dict/:id` | 整行更新单条 |
| DELETE | `/dict/:id` | `/api/dict/:id` | 删除单条 |
| POST | `/dict/array/fetch` | `/api/dict/array/fetch` | 大结果集数组提取，`size` 最大 5000 |
| POST | `/dict/batch/query` | `/api/dict/batch/query` | 按 ID 数组批量查询 |
| POST | `/dict/batch/insert` | `/api/dict/batch/insert` | 数组绑定批量插入 |
| PUT | `/dict/batch` | `/api/dict/batch` | 数组绑定批量更新 |
| DELETE | `/dict/batch` | `/api/dict/batch` | 数组绑定批量删除 |

### 3. 通用约定

- 除 `/health` 外，请求和响应都使用 `Content-Type: application/json`。
- 成功响应：

```json
{"code":0,"data":{}}
```

- 失败响应：

```json
{"code":400,"msg":"invalid payload","data":null}
```

- `code` 与 HTTP 状态码一致。常见状态码：
  - `200`：查询/更新/删除成功
  - `201`：创建成功
  - `400`：参数或 JSON 格式错误
  - `404`：记录不存在
  - `500`：数据库或服务端错误

### 4. 字典行字段

查询接口返回的 `items` 元素（或单条查询的 `data`）字段如下，字段名已由数据库大写列名转成小写：

| 字段 | 类型 | 说明 |
|---|---|---|
| `id_no` | number | 主键 ID |
| `dict_type` | string | 字典类型 |
| `dict_code` | string | 字典编码 |
| `dict_label` | string | 字典标签 |
| `dict_sort` | number | 排序值 |
| `parent_id` | number | 父级 ID，根节点为 0 |
| `is_default` | number | 是否默认，0/1 |
| `is_status` | number | 状态值，0..99 |
| `note_msg` | string/null | 备注 |
| `ext_json` | string/null | 扩展 JSON 字符串（数据库 CLOB） |
| `create_time` | string/null | `YYYY-MM-DD HH24:MI:SS` |
| `modify_time` | string/null | `YYYY-MM-DD HH24:MI:SS` |
| `create_by` | string/null | 创建人 |
| `modify_by` | string/null | 修改人 |

示例：

```json
{
  "id_no": 1000,
  "dict_type": "LICENSE_TYPE",
  "dict_code": "A1",
  "dict_label": "A1 大型客车",
  "dict_sort": 1,
  "parent_id": 0,
  "is_default": 0,
  "is_status": 1,
  "note_msg": null,
  "ext_json": "{}",
  "create_time": "2026-12-03 09:59:40",
  "modify_time": null,
  "create_by": "admin",
  "modify_by": null
}
```

### 5. 写接口字段约束

`POST /dict`、`PUT /dict/:id`、批量插入/更新的对象使用同一套字段规则：

| 字段 | 必填 | 类型 | 约束 |
|---|---|---|---|
| `dictType` | 是 | string | 最长 64 |
| `dictCode` | 是 | string | 最长 64 |
| `dictLabel` | 是 | string | 最长 128 |
| `dictSort` | 否 | integer | 默认 0，范围 0..99999999 |
| `parentId` | 是 | integer | 范围 0..99999999，0 表示根节点 |
| `isDefault` | 否 | integer | 默认 0，范围 0..1 |
| `isStatus` | 否 | integer | 默认 1，范围 0..99 |
| `createBy` | 创建时必填 | string | 最长 32 |
| `modifyBy` | 更新时必填 | string | 最长 32 |
| `noteMsg` | 否 | string/null | 最长 512 |
| `extJson` | 否 | string/null | 字符串，不限制长度 |
| `id` | 批量更新必填 | integer | 正整数，范围 1..99999999 |

说明：

- `PUT /dict/:id` 是整行覆盖，不是 PATCH；未提供的可选字段会写成 `NULL`。
- `PUT /dict/:id` 的路径 id 优先，body 中的 `id` 会被忽略。
- `POST /dict` 的 `id` 由 `SEQ_DICT_ID.NEXTVAL` 生成，不接受客户端传 id。

---

### 6. GET `/health`

服务存活检查，qboot 内置。

```sh
curl http://127.0.0.1:8085/health
```

返回：

```json
{"status":"up"}
```

---

### 7. GET `/dict/types`

返回去重后的字典类型列表。

```sh
curl http://127.0.0.1:8085/dict/types
```

返回：

```json
{"code":0,"data":["GENDER","LICENSE_STATUS","LICENSE_TYPE"]}
```

---

### 8. GET `/dict/search`

分页条件查询，适合页面列表。

| 查询参数 | 必填 | 默认值 | 说明 |
|---|---|---|---|
| `dictType` | 否 | 空 | 精确匹配 `DICT_TYPE` |
| `dictCode` | 否 | 空 | 精确匹配 `DICT_CODE` |
| `label` | 否 | 空 | `DICT_LABEL LIKE '%label%'` |
| `status` | 否 | 空 | 精确匹配 `IS_STATUS`，0..99 |
| `offset` | 否 | `0` | 起始行 |
| `size` | 否 | `20` | 每页行数，范围 1..200 |

```sh
curl 'http://127.0.0.1:8085/dict/search?dictType=GENDER&status=1&offset=0&size=20'
```

返回：

```json
{
  "code": 0,
  "data": {
    "total": 15,
    "offset": 0,
    "size": 20,
    "items": []
  }
}
```

设置 `Q_DICT_LABEL_PREFIX` 后，返回的 `dict_label` 会在服务端加前缀，并写入 `dict` 分类日志。

---

### 9. GET `/dict/:id`

按主键查询单条。

```sh
curl http://127.0.0.1:8085/dict/1000
```

成功返回字典行对象；失败：

- `400 invalid id`：id 非法（非正整数或超过 99999999）
- `404 dict not found`：记录不存在

---

### 10. POST `/dict`

创建单条字典。

请求体：

```json
{
  "dictType": "GENDER",
  "dictCode": "QBOOT_TEST",
  "dictLabel": "测试字典",
  "dictSort": 100,
  "parentId": 0,
  "isDefault": 0,
  "isStatus": 1,
  "createBy": "qboot",
  "noteMsg": "smoke",
  "extJson": "{}"
}
```

```sh
curl -X POST -H 'Content-Type: application/json' \
  -d '{"dictType":"GENDER","dictCode":"QBOOT_TEST","dictLabel":"测试字典","dictSort":100,"parentId":0,"isStatus":1,"createBy":"qboot"}' \
  http://127.0.0.1:8085/dict
```

成功 `201`：

```json
{"code":0,"data":{"id":1020,"affected":1}}
```

---

### 11. PUT `/dict/:id`

整行更新单条字典，`id` 来自路径。

```sh
curl -X PUT -H 'Content-Type: application/json' \
  -d '{"dictType":"GENDER","dictCode":"B1","dictLabel":"已更新","dictSort":1,"parentId":0,"isStatus":1,"modifyBy":"qboot"}' \
  http://127.0.0.1:8085/dict/1019
```

成功 `200`：

```json
{"code":0,"data":{"id":1019,"affected":1}}
```

失败：`400 invalid id` / `400 invalid payload` / `404 dict not found`。

---

### 12. DELETE `/dict/:id`

删除单条字典。

```sh
curl -X DELETE http://127.0.0.1:8085/dict/1019
```

成功 `200`：

```json
{"code":0,"data":{"id":1019,"affected":1}}
```

失败：`400 invalid id` / `404 dict not found`。

---

### 13. POST `/dict/array/fetch`

大结果集数组提取查询，支持分页。适合一次读取几千行。

| 请求字段 | 必填 | 默认值 | 说明 |
|---|---|---|---|
| `dictType` | 否 | null | 精确匹配 |
| `dictCode` | 否 | null | 精确匹配 |
| `label` | 否 | null | 模糊匹配 |
| `status` | 否 | null | 精确匹配，0..99 |
| `offset` | 否 | `0` | 起始行 |
| `size` | 否 | `5000` | 每页行数，范围 1..5000 |

```sh
curl -X POST -H 'Content-Type: application/json' \
  -d '{"dictType":"GENDER","status":1,"offset":0,"size":5000}' \
  http://127.0.0.1:8085/dict/array/fetch
```

返回：

```json
{
  "code": 0,
  "data": {
    "total": 12000,
    "offset": 0,
    "size": 5000,
    "limit": 5000,
    "hasMore": true,
    "items": []
  }
}
```

前端翻页时用 `hasMore` 判断，并把 `offset` 增加本页实际返回行数。这个接口是 SELECT 的“数组提取”，不是 DML 数组绑定；底层 Oracle 驱动按 `ORA_FETCH_ARRAY=5000` 批量取数。

---

### 14. POST `/dict/batch/query`

按 ID 数组批量查询。请求体是整数数组，1..5000 项。

```sh
curl -X POST -H 'Content-Type: application/json' \
  -d '[101,102,103]' \
  http://127.0.0.1:8085/dict/batch/query
```

返回：

```json
{"code":0,"data":{"total":3,"items":[]}}
```

说明：这不是 DML 数组绑定。mapper 用 `<foreach>` 展开成 `IN (?,?,...)`，因为 `SELECT` 不支持 `executeMany()`。

---

### 15. POST `/dict/batch/insert`

数组绑定批量插入。请求体是对象数组，1..5000 项；每项字段规则同创建接口，但不需要传 `id`。

```sh
curl -X POST -H 'Content-Type: application/json' \
  -d '[
    {"dictType":"GENDER","dictCode":"B1","dictLabel":"批量1","dictSort":1,"parentId":0,"isStatus":1,"createBy":"qboot"},
    {"dictType":"GENDER","dictCode":"B2","dictLabel":"批量2","dictSort":2,"parentId":0,"isStatus":1,"createBy":"qboot"}
  ]' \
  http://127.0.0.1:8085/dict/batch/insert
```

成功 `201`：

```json
{"code":0,"data":{"ids":[1019,1020],"affected":2}}
```

ID 由 `SEQ_DICT_ID` 一次预取，Oracle 底层走 `dpiStmt_executeMany()` 数组绑定。

---

### 16. PUT `/dict/batch`

数组绑定批量更新。请求体是对象数组，1..5000 项；每项必须带 `id`，操作人字段是 `modifyBy`。

```sh
curl -X PUT -H 'Content-Type: application/json' \
  -d '[{"id":1019,"dictType":"GENDER","dictCode":"B1","dictLabel":"已更新","dictSort":1,"parentId":0,"isStatus":1,"modifyBy":"qboot"}]' \
  http://127.0.0.1:8085/dict/batch
```

成功 `200`：

```json
{"code":0,"data":{"affected":1}}
```

如果任一行 id 不存在，返回 `404 some dict rows not found` 并整体回滚。

---

### 17. DELETE `/dict/batch`

数组绑定批量删除。请求体是整数 ID 数组，1..5000 项。

```sh
curl -X DELETE -H 'Content-Type: application/json' \
  -d '[1019,1020]' \
  http://127.0.0.1:8085/dict/batch
```

成功 `200`：

```json
{"code":0,"data":{"affected":2}}
```

如果任一行 id 不存在，返回 `404 some dict rows not found` 并整体回滚。

## 构建

构建脚本不再编译 qboot，直接使用环境变量 `QBOOT_LIB` 指向已经安装好的 qboot 库。

```sh
export QBOOT_LIB=/home/qiao/q_c_boot/lib

cd v_service/dict_service
sh build.sh
```

`QBOOT_LIB` 可以是：

- qboot 安装目录下的 `lib` 目录，例如 `/home/qiao/q_c_boot/lib`
- qboot 安装前缀，例如 `/home/qiao/q_c_boot`
- 某个 `libq_*.a` / `libq_*.so` 文件
- `qboot-config.cmake` 文件本身

可覆盖的变量：

- `SERVICE_BUILD_DIR`：服务构建目录，默认 `build`
- `JOBS`：并行编译数

## 运行

```sh
cd scripts
sh run.sh
```

或指定端口：

```sh
Q_SERVER_PORT=18105 sh run.sh
```

生产环境建议复制 `conf/dict_service.env.example` 为 `conf/dict_service.env`，限制权限后通过 systemd 加载：

```sh
sudo cp deploy/dict_service.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now dict_service
```

## 配置

默认配置是 `conf/dict_service.ini`。连接信息只写非敏感字段，所有配置项都可用 qboot 的环境变量规则 `Q_<SEC>_<KEY>` 覆盖，例如：

```sh
Q_DB_DRIVER=oracle
Q_DB_HOST=192.168.19.1
Q_DB_PORT=1521
Q_DB_SERVICE=vms3
Q_DB_USER=db_vmsadm
Q_DB_CHARSET=AL32UTF8
Q_SERVER_PORT=8085
Q_MAPPER_DIR=/home/qiao/work/qboot/v_service/dict_service/mapper
Q_LOG_DIR=/home/qiao/work/qboot/v_service/dict_service/logs
Q_MAPPER_DEBUG=1
```

数据库密码不能明文写进 ini、env 文件、源码默认值或任何仓库文件。生产环境有三种来源：

```sh
# 方式一：由 secret manager / systemd Credentials 直接注入明文
Q_DB_PASSWORD=<由 secret manager 注入>

# 方式二：指向 0600 权限的 secret 文件，内容可为明文或 enc:v1: 密文
Q_DB_PASSWORD_FILE=/run/secrets/dict_service_db_password

# 方式三：ini 中存 AES-256-GCM 密文（见下文）
```

**在 ini 中存加密密码**

密钥不写进 ini，只从 `Q_DB_PASSWORD_KEY`（64 位 hex）或 `Q_DB_PASSWORD_KEY_FILE`（32 字节原始密钥或 64 位 hex 文本）注入。先生成密文：

```sh
# q_crypto_tool 由 qboot 的 tools 构建，安装后位于 PATH；未安装时用 qboot/build/bin/q_crypto_tool
# -p 传明文；-k 把加密结果打印到屏幕；自动生成密钥打印到 stderr
q_crypto_tool encrypt -p 123456 -k

# 也可以把加密结果写入文件
q_crypto_tool encrypt -p 123456 -f /tmp/dict_db_password.enc
```

已有密钥时用长选项：

```sh
printf '%s' '<真实密码>' | q_crypto_tool encrypt --key "$Q_DB_PASSWORD_KEY"
printf '%s' '<真实密码>' | q_crypto_tool encrypt --key-file /run/secrets/dict_service_db_key
```

把输出的 `enc:v1:...` 写入配置：

```ini
[db]
password = enc:v1:BASE64_IV_TAG_CIPHERTEXT
```

服务启动时解密并注入 DSN。若 ini 中 `password` 不是 `enc:v1:` 开头，启动会直接失败，避免误把明文写进文件。密码里的 `@ : ? &` 等特殊字符会被自动百分号编码；日志和 DSN 解析错误都不会回显密码或密钥。兼容场景下仍可注入完整 `Q_DB_URL`，但不要把带密码的 URL 写入任何文件。

数据库字符集由 `[db] charset` 或 `Q_DB_CHARSET` 控制，Oracle 默认 `AL32UTF8`。不含密码的 DSN 示例：

```text
oracle://user@host:1521/service?charset=AL32UTF8
```

qboot 的 DSN 默认字符集规则：MySQL=`utf8mb4`，Oracle=`AL32UTF8`，达梦=`UTF-8`。

### 注册到网关（Consul）

服务注册默认关闭。开启后使用 qboot 的 `q_reg_start()` 注册到 Consul，并启动 TTL 心跳；进程退出时自动注销。注册失败只写错误日志，服务仍可本地访问。

```ini
[consul]
enable     = 1
addr       = 127.0.0.1:8500
host       = 192.168.19.20
service    = dict-service
ttl        = 10
```

也可用环境变量覆盖：

```sh
Q_CONSUL_ENABLE=1
Q_CONSUL_ADDR=127.0.0.1:8500
Q_CONSUL_HOST=192.168.19.20
Q_CONSUL_SERVICE=dict-service
Q_CONSUL_TTL=10
```

注册 tags 固定为 `v1` / `dict`；网关按 `service` 名发现实例。

结果加工示例：设置 `Q_DICT_LABEL_PREFIX` 后，`/dict/search` 会在返回前给 `dict_label` 加前缀，把修改前后写入 `logs/dict-service.dict.log`，再把加工后的结果返回前端：

```sh
Q_DICT_LABEL_PREFIX='[API] ' sh scripts/run.sh
```

## Oracle 与 LOB

- DSN 格式：`oracle://user:pass@host:1521/SERVICE`
- 当前环境连接库位于 `/opt/oracle/instantclient_21_11`，`run.sh` 会自动把它加入 `LD_LIBRARY_PATH`
- `EXT_JSON` 是 `CLOB`，驱动使用 LOB locator 加 `dpiLob_readBytes()` 分块读取，不依赖 `DBMS_LOB.SUBSTR`
- `BLOB` 列在 mapper JSON 输出中编码为 base64 字符串

## 冒烟

服务启动后执行：

```sh
cd scripts
sh smoke.sh
```

冒烟检查 `/health`、`/dict/types`、`/dict/search` 和带 `status` 过滤的检索。

需要同时验证写接口时：

```sh
SMOKE_WRITE=1 sh smoke.sh
```

它会创建一条测试字典、更新、再删除，并用 `trap` 保证异常时也清理测试数据。

## 排障

- 找不到 `qboot-config.cmake`：检查 `QBOOT_LIB` 是否指向已安装的 qboot `lib` 目录
- 运行时报找不到 `libodpic.so` / `libclntsh.so`：设置 `ORACLE_CLIENT_LIB_DIR` 或检查 `LD_LIBRARY_PATH`
- 查询参数不生效：打开 `Q_MAPPER_DEBUG=1`，查看 `logs/dict-service.sql.log`
