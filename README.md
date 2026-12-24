# Platform Sandbox

本项目是 Semple 的独立联调沙箱。当前模拟小红书 token、钱包转账、查单和余额查询接口，不校验真实授权凭据，也不会请求小红书。请只使用虚构的 `secret`、`auth_code` 和 `refresh_token`。

## Semple 沙箱数据库导入

仅在用于联调的空数据库中，按顺序导入以下三个文件：

1. [表结构和数据库对象](sql/semple_manager_schema.sql)
2. [数据第一份](sql/semple_manager_data_01.sql)
3. [数据第二份](sql/semple_manager_data_02.sql)

三份脚本必须导入同一个数据库。两份数据脚本各自设置字符集和外键检查，可以分别运行，但不能互换顺序，也不要重复导入。

## 模块划分

四个模块共用一个 Maven 工程和 Spring Boot 启动入口；以下包均位于 `com.example.project` 下。

| 模块 | 包 | 当前职责 |
| --- | --- | --- |
| 小红书 | [`xhs`](src/main/java/com/example/project/xhs/package-info.java) | Token、钱包转账及入库、查单和余额查询 |
| 巨量引擎 | [`oceanengine`](src/main/java/com/example/project/oceanengine/package-info.java) | 骨架，预留巨量平台适配 |
| 腾讯广告 | [`tencent`](src/main/java/com/example/project/tencent/package-info.java) | 骨架，预留腾讯平台适配 |
| 资金引擎 | [`fundingengine`](src/main/java/com/example/project/fundingengine/package-info.java) | 骨架，预留跨平台资金计算和结果落库 |

小红书当前的钱包事务仍由小红书模块负责，现有接口和配置不变。三个新模块暂不提供接口，也不写库。

## 小红书 Token 联调

`POST /xhs/oauth/token` 同时处理首次获取和刷新。Semple 与沙箱运行在同一主机时，两个 URL 配置键可指向同一地址：Docker 部署使用 `http://127.0.0.1:18080/xhs/oauth/token`，直接运行 Java 使用 `http://127.0.0.1:8080/xhs/oauth/token`。JSON 请求包含 `app_id`（字符串或整数）、`secret`，以及二选一的 `auth_code` 或 `refresh_token`。首次请求示例：

```json
{"app_id":"123","secret":"test-secret","auth_code":"test-code"}
```

成功响应在 `data.access_token` 返回新值，并附上 Semple 发起刷新所需的模拟 `data.refresh_token`。每次成功签发都会替换该应用在 Redis 中的当前 access token。部署本版本前签发的旧 token 需要重新获取或刷新，才能用于转账校验。运行后可从 `/v3/api-docs` 查看接口文档。

## 充值与退款联调

将 Semple 的 `xhs.transferUrl` 指向沙箱的 `POST /xhs/transfer`，例如 `http://127.0.0.1:18080/xhs/transfer`。此路由仅在 `mysql` profile 启用时提供。运行前需自行准备以下配置和数据：

1. 在沙箱数据库中确认钱包相关的四张表存在；仅在尚未初始化的沙箱数据库中执行 [钱包建表脚本](sql/xhs_wallet_schema.sql)。准备已启用的账户、钱包，及两侧对应的资金类型余额行。应用账号需要这四张表的读取权限、对账户表和余额表执行 `SELECT ... FOR UPDATE` 的权限、余额表的更新权限和流水表的插入权限。
2. 设置应用到主账户的映射，例如 PowerShell：`$env:SPRING_APPLICATION_JSON = '{"sandbox":{"xhs":{"transfer":{"app-users":{"123":"sandbox-user"}}}}}'`。左边的 `123` 是签发 token 时的 `app_id`，右边的 `sandbox-user` 必须与用于发起转账的 `user_id` 和沙箱账户数据相同。未配置映射时拒绝转账。Docker 启动时按需加 `-e SPRING_APPLICATION_JSON`。
3. 用该 `app_id` 获取新 token，请求头传 `access-token`；提交 Semple 的 JSON 请求：

```json
{
  "user_id": "sandbox-user",
  "from_wallet": {"virtual_seller_id": "sandbox-seller", "wallet_type": 0},
  "to_wallet": {"virtual_seller_id": "sandbox-customer", "wallet_type": 0},
  "business_no": "sandbox-biz-001",
  "request_no": "sandbox-request-001",
  "amount": "100.00",
  "partTransfer": false
}
```

充值时，转出钱包必须归调用方主账户，转入钱包可以归另一账户。退款使用同一路由和请求字段，不传单独的退款标记：`user_id` 仍为主账户，`from_wallet.virtual_seller_id` 改为广告子账户，`to_wallet.virtual_seller_id` 改为主账户自己的代理钱包，并为新退款填写新的 `business_no` 和 `request_no`。

退款需在同一份配置中加入 `sandbox.xhs.transfer.refund-sellers`，键是主账户的 `user_id`，值是允许该主账户操作退款的子账户 `virtual_seller_id` 列表。例如：

```powershell
$env:SPRING_APPLICATION_JSON = '{"sandbox":{"xhs":{"transfer":{"app-users":{"123":"sandbox-user"},"refund-sellers":{"sandbox-user":["sandbox-customer"]}}}}}'
```

未配置的子账户不能退款，已配置的子账户也只能退至该主账户自己的钱包。无需迁移表结构。

沙箱只支持全额、同资金类型转账；资金类型为 `0`（现金）、`1`（授信）或 `4`（赔付返货）。双方都要开通相应资金类型，只有转出方需要有足够余额。同一调用方和请求单号、且参数一致时返回原转账单号，不再次扣款。结果沿用 Semple 读取的 HTTP 200 业务响应：成功时 `data` 含 `transfer_no`、`apply_amount`、`actual_amount`；失败时 `success=false` 并返回 `code`、`msg`。

### 查询转账状态

将 Semple 的 `xhs.qransferQueryUrl` 指向沙箱的 `POST /xhs/transfer/query`，例如 `http://127.0.0.1:18080/xhs/transfer/query`。该路由仅在 `mysql` profile 下启用，复用转账所用的 `access-token` 请求头和应用到主账户的授权映射。请求示例：

```json
{"user_id":"sandbox-user","virtual_seller_id":"sandbox-customer","request_no":"sandbox-request-001"}
```

`request_no` 是发起转账时传入的请求单号，不是沙箱返回的 `transfer_no`。卖家 ID 必须对应转入或转出钱包。查到该主账户的同单号双边流水时，返回 HTTP 200：

```json
{"success":true,"data":{"status":"SUCCESS"}}
```

未查到匹配流水时仍返回 HTTP 200，例如 `{"success":false,"code":40001,"msg":"查询失败","request_id":"req-001"}`。沙箱不记录未入账订单，因而不返回 `FAIL` 或 `PROCESSING`。查单只读，不更新余额或流水，无需迁移表结构。

### 查询账户与钱包余额

将 Semple 的 `xhs.xhsBalanceQueryUrl` 指向沙箱的 `POST /xhs/wallet/balance/query`，例如 `http://127.0.0.1:18080/xhs/wallet/balance/query`。此路由仅在 `mysql` profile 启用时提供。请求传 `access-token` 和 `Content-Type: application/json`：

```json
{"user_id":"sandbox-user","virtual_seller_id_list":["sandbox-customer"]}
```

`user_id` 是与应用授权映射一致的调用方主账户 ID；`virtual_seller_id_list` 是非空的待查钱包 ID 列表。只返回启用的自有钱包及 `sandbox.xhs.transfer.refund-sellers` 中已授权给调用方的启用钱包，忽略未匹配、无权限或停用的钱包；结果按请求顺序去重，没有可查询的钱包时返回空列表。

```json
{
  "success": true,
  "data": {
    "wallet_balance_list": [
      {
        "virtual_seller_id": "sandbox-customer",
        "balance_list": [
          {"wallet_type": 0, "available_balance": "100.00"},
          {"wallet_type": 1, "available_balance": "200.00"},
          {"wallet_type": 4, "available_balance": "30.00"}
        ]
      }
    ]
  }
}
```

余额取自 `xhs_wallet_balance.balance`，以十进制字符串返回，不丢弃小数精度；未开通的资金类型返回 `"0.00"`。查询不修改余额或流水，无需迁移表结构。鉴权、请求校验或读取失败时返回 HTTP 200，响应为 `success=false`、`code=40001`、`msg` 和 `request_id`。

**不要对外开放沙箱。** 模拟 OAuth 不校验真实凭据，应用映射只用于模拟授权，并不能把 token 签发接口变成真实身份验证。

## Docker 部署：接入已有 MySQL 和 Redis（PowerShell）

需要 Java 21、Docker，以及已有的 `mysql`（MySQL 8.4）和 `platform-sandbox`（Redis 7）容器。若容器未运行，用 `docker start` 启动原容器即可。先打包并构建应用镜像：

```powershell
.\mvnw.cmd package
docker build -t platform-sandbox:local .
```

首次部署时创建专用网络，并把两个容器接入。网络或成员已存在时，跳过对应命令；无需重建容器或调整已发布端口：

```powershell
docker network create platform-sandbox-net
docker network connect platform-sandbox-net mysql
docker network connect platform-sandbox-net platform-sandbox
```

下例连接 `mysql` 容器中的 `platform-sandbox` 数据库。将专用 MySQL 账号的用户名和密码分别设到当前 PowerShell 进程的 `SPRING_DATASOURCE_USERNAME` 和 `SPRING_DATASOURCE_PASSWORD` 环境变量，不要提交到仓库。仅做连通性验证时使用目标库的只读账号；转账联调仍需按上节准备账号权限和数据。应用不会自动执行建表脚本。应用容器只在宿主机回环地址发布 HTTP 端口：

```powershell
docker run -d --name platform-sandbox-app `
  --network platform-sandbox-net `
  -p 127.0.0.1:18080:8080 `
  -e SPRING_PROFILES_ACTIVE=mysql `
  -e 'SPRING_DATASOURCE_URL=jdbc:mysql://mysql:3306/platform-sandbox?sslMode=REQUIRED' `
  -e SPRING_DATASOURCE_USERNAME `
  -e SPRING_DATASOURCE_PASSWORD `
  -e SPRING_DATA_REDIS_HOST=platform-sandbox `
  platform-sandbox:local
```

启动后用 `Invoke-RestMethod http://127.0.0.1:18080/actuator/health | ConvertTo-Json -Depth 4` 验证。`components.db` 和 `components.redis` 均应为 `UP`；健康检查不写入业务数据。Docker 部署通过容器名访问依赖，不使用宿主机发布的 3306、6379 端口。可单独停止或启动 `platform-sandbox-app`，不影响 MySQL 和 Redis。请勿分享包含容器环境变量的完整 `docker inspect` 输出。

## 本机启动与测试（PowerShell）

需要 Java 21 和 Docker。不启用 `mysql` 配置时，仅使用 Redis，保持现有 token 开发流程。启动一个临时 Redis（主机端口由 Docker 分配）：

```powershell
$sandboxRedis = docker run --rm -d -p 127.0.0.1::6379 redis:7.4
$sandboxRedisPort = (docker port $sandboxRedis 6379/tcp).Split(':')[-1]
$env:SPRING_DATA_REDIS_PORT = $sandboxRedisPort
./mvnw.cmd spring-boot:run
```

退出应用后，可复用同一个临时 Redis 跑 token 测试并清理：

```powershell
$env:SANDBOX_TEST_REDIS_PORT = $sandboxRedisPort
./mvnw.cmd clean verify
docker stop $sandboxRedis
Remove-Item Env:SANDBOX_TEST_REDIS_PORT,Env:SPRING_DATA_REDIS_PORT
```

未设置 `SANDBOX_TEST_REDIS_PORT` 时，构建跳过真实 Redis 集成测试，不会连到本机其他 Redis 实例。

若还要运行钱包接口集成测试，在停止临时 Redis 前启动一个全新、用后即删的 MySQL 容器。测试会执行建表脚本和写入测试数据，不要把环境变量指向已有数据库：

```powershell
$sandboxMySql = docker run --rm -d -p 127.0.0.1::3306 `
  -e MYSQL_ROOT_PASSWORD=isolated-xhs-test-root -e MYSQL_DATABASE=xhs_transfer_test `
  -e MYSQL_USER=xhs_test -e MYSQL_PASSWORD=isolated-xhs-test mysql:8.4
$env:SANDBOX_TEST_MYSQL_PORT = (docker port $sandboxMySql 3306/tcp).Split(':')[-1]
$env:SANDBOX_TEST_REDIS_PORT = $sandboxRedisPort
# 等 MySQL 初始化完成后再运行
./mvnw.cmd clean verify
docker stop $sandboxMySql
Remove-Item Env:SANDBOX_TEST_MYSQL_PORT
```
