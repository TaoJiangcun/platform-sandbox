# 项目纲要

platform-sandbox 是 semple-manager-project 的独立沙箱，用于验证平台 API 调用、试验集成方案和复现问题，避免直接改动主项目。


默认现有账户表实际记录子账户；

## 小红书 Token

- 入口：`POST /xhs/oauth/token`，由 [XhsTokenController.issueToken](../../src/main/java/com/example/project/controller/XhsTokenController.java) 接收。首次获取传 `app_id`、`secret` 和 `auth_code`；刷新用同一路由，将 `auth_code` 换为 `refresh_token`。
- 作用：供 Semple 本地联调获取和刷新模拟令牌，不向小红书请求，也不校验真实授权凭据。[XhsTokenService](../../src/main/java/com/example/project/service/XhsTokenService.java) 通过 Redis 保存每个应用的当前 access token，有效期为 2 小时；成功签发新 token 后，旧 token 不再用于转账鉴权。

## 小红书钱包转账

- 入口：`POST /xhs/transfer`，由 [XhsTransferController.transfer](../../src/main/java/com/example/project/controller/XhsTransferController.java) 接收，仅在 `mysql` profile 启用时提供。Semple 通过 `xhs.transferUrl` 接入，并在 `access-token` 请求头传入沙箱签发的当前 token。联调需要钱包表、对应账户及余额数据、数据库记账权限和应用到主账户的授权映射。
- 作用：同一路由模拟充值和退款。充值从主账户自己的钱包转出；退款仅允许已授权的广告子账户钱包转回主账户自己的钱包。[XhsTransferService](../../src/main/java/com/example/project/service/XhsTransferService.java) 仅处理同资金类型的全额划拨，在同一 MySQL 事务中更新两侧余额并记录出入两条流水；同一主账户以相同请求单号和参数重试不会重复扣款。
- 查单入口：`POST /xhs/transfer/query`，由 [XhsTransferController.queryTransfer](../../src/main/java/com/example/project/controller/XhsTransferController.java) 接收。Semple 通过 `xhs.qransferQueryUrl` 接入；查到归属调用主账户、与请求单号和交易方匹配的双边流水时返回 `SUCCESS`，否则返回查询失败。
- 余额查询入口：`POST /xhs/wallet/balance/query`，Semple 通过 `xhs.xhsBalanceQueryUrl` 接入。只读查询有效调用方的自有及已授权钱包，按卖家 ID 批量从 `xhs_wallet_balance.balance` 读取现金、授信和赔付返货余额。

配置和请求示例见 [README](../../README.md)。
