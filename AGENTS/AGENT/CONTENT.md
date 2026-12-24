# 项目纲要

platform-sandbox 是 `semple-manager-project`（下文简称 Semple）的独立沙箱，用于验证平台 API 调用、试验集成方案和复现问题，避免直接改动主项目。目前仅小红书模块已实现聚光 Token 获取与刷新、钱包充值与退款、转账查单及钱包余额查询。

沙箱不会向小红书发请求，也不校验真实授权凭据；联调只用虚构凭据和测试数据，不对外开放。

## 模块边界

- 小红书（`com.example.project.xhs`）：包含 Controller、Service、Mapper、配置与数据模型，保留现有钱包计算和入库事务。
- 巨量引擎（`com.example.project.oceanengine`）与腾讯广告（`com.example.project.tencent`）：各自预留平台适配；接口资料见 [平台 API 调用清单](../../markdown/平台API调用清单.md)，尚未提供沙箱接口。
- 资金引擎（`com.example.project.fundingengine`）：预留平台无关的资金计算与结果落库，尚未实现业务，不参与现有小红书事务。
- 四个模块共用根包下的 Spring Boot 启动入口和部署产物；模块内部沿用项目分层约定。

## 运行依赖

- 项目使用 Java 21、Spring Boot 和 Maven Wrapper。默认只提供 Token 模拟接口，依赖 Redis；启用 `mysql` profile 后，额外提供转账、查单和钱包余额查询接口，并连接 MySQL。应用启动时不会自动建表或执行迁移。
- 本机启动默认监听 `127.0.0.1:8080`；按 [README](../../README.md) 部署 Docker 时，宿主机入口为 `127.0.0.1:18080`。用 `/actuator/health` 检查依赖连通性，用 `/v3/api-docs` 查看接口定义。

## 账户、钱包与授权

- [钱包建表脚本](../../sql/xhs_wallet_schema.sql) 定义四张表：`xhs_account` 记录账户，`user_id` 用于识别调用主账户，`virtual_seller_id` 用于定位钱包；`xhs_wallet` 关联账户，每个账户至多一个钱包；`xhs_wallet_balance` 按钱包和资金类型分别记账；`xhs_wallet_ledger` 记录转出（`OUT`）和转入（`IN`）流水。
- 存量账户沿用默认视作子账户的约定。[主子账户迁移脚本](../../sql/xhs_account_add_main_account_id.sql) 为 `xhs_account` 增加可空的 `main_account_id`，引用主账户的内部 `id`，但不回填存量归属。迁移后已有行的该字段均为 `NULL`，不能据此直接判定为主账户；需先核对并回填归属。
- 当前接口不读取 `main_account_id` 做鉴权。三个钱包接口均要求在 `access-token` 请求头传入沙箱签发的当前 Token，并通过 `sandbox.xhs.transfer.app-users` 校验该应用是否获准使用请求中的主账户 `user_id`。退款与余额查询还使用 `sandbox.xhs.transfer.refund-sellers` 限定主账户可操作的子账户卖家 ID；执行迁移不能替代这些配置。

## 小红书 Token

- 入口：`POST /xhs/oauth/token`，由 [XhsTokenController.issueToken](../../src/main/java/com/example/project/xhs/controller/XhsTokenController.java) 接收。Semple 的 `xhs.getTokenUrl` 与 `xhs.refreshTokenUrl` 都指向此路由。请求传 `app_id`（字符串或整数）、`secret`，以及二选一的 `auth_code`（首次获取）或 `refresh_token`（刷新）。
- 作用：[XhsTokenServiceImpl](../../src/main/java/com/example/project/xhs/service/impl/XhsTokenServiceImpl.java) 为每个应用在 Redis 保存当前 access token，有效期为 2 小时。成功响应同时提供模拟 refresh token；新 access token 签发成功后，旧 access token 不能再用于钱包接口鉴权。

## 小红书钱包转账

- 入口：`POST /xhs/transfer`，由 [XhsTransferController.transfer](../../src/main/java/com/example/project/xhs/controller/XhsTransferController.java) 接收，对应 Semple 的 `xhs.transferUrl`。联调需预先准备已启用的账户和钱包、两侧对应的资金类型余额行，以及数据库记账权限。
- 作用：充值从主账户自有钱包转出；退款仅允许已授权的广告子账户钱包转回主账户自有钱包。[XhsTransferServiceImpl](../../src/main/java/com/example/project/xhs/service/impl/XhsTransferServiceImpl.java) 只支持按请求金额全额划拨，不因余额不足而部分转账；两侧资金类型必须相同（`0` 现金、`1` 授信、`4` 赔付返货）。扣款、入账和两条流水在同一 MySQL 事务内完成；同一主账户以相同 `request_no` 和参数重试时返回原转账结果，不重复扣款。

## 小红书转账查单

- 入口：`POST /xhs/transfer/query`，由 [XhsTransferController.queryTransfer](../../src/main/java/com/example/project/xhs/controller/XhsTransferController.java) 接收，对应 Semple 的 `xhs.qransferQueryUrl`（沿用现有拼写）。
- 作用：只读查询调用主账户以 `request_no` 发起的转账，卖家 ID 须对应任一交易钱包。匹配到双边入账流水时返回 `SUCCESS`；否则返回查询失败，不推断 `FAIL` 或 `PROCESSING`。`request_no` 是发起转账时传入的请求单号，不是响应中的 `transfer_no`。

## 小红书钱包余额查询

- 入口：`POST /xhs/wallet/balance/query`，由 [XhsTransferController.queryWalletBalance](../../src/main/java/com/example/project/xhs/controller/XhsTransferController.java) 接收，对应 Semple 的 `xhs.xhsBalanceQueryUrl`。
- 作用：按 `virtual_seller_id_list` 批量只读查询调用主账户的自有及已授权钱包。忽略不存在、停用或未授权的钱包，按请求顺序去重；无可查钱包时返回空列表。各资金类型余额从 `xhs_wallet_balance.balance` 读取，以十进制字符串返回，未开通的资金类型返回 `"0.00"`。

## 联调资料

- 启动配置、数据库权限、沙箱请求示例及隔离测试方法见 [README](../../README.md)。集成测试应使用临时 Redis/MySQL，不连接已有业务数据库。
- Semple 的调用点、报文字段和状态判定见 [平台 API 调用清单](../../markdown/平台API调用清单.md) 的“小红书聚光”章节。
