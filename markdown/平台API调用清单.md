# 平台 API 调用清单

> 扫描范围：项目后端中直接调用腾讯广告、小红书聚光、巨量引擎（含巨量广告、巨量千川及钱包）的平台 API。清单按业务接口归并同一接口的查询/重试调用；飞书、微信、快手、内部服务及只接收平台回调的接口不在本清单范围内。URL 配置值来自运行配置（常见为 Nacos），代码中主要通过配置键引用，本文不抄录密钥或环境地址。
>
> “沙箱优先级”是针对前序自建资金沙箱讨论的建议，不代表平台提供沙箱。P0 为资金测试闭环必需，P1 为账户、余额、授权等必要依赖，P2 为其余查询/管理 API。

## 腾讯广告

实现入口：[TencentApiServiceImpl.java](../semple-manager-common/src/main/java/com/semple/manager/common/service/impl/TencentApiServiceImpl.java)、[TencentConfig.java](../semple-manager-common/src/main/java/com/semple/manager/common/config/TencentConfig.java)

| 接口/用途 | 方法 | 配置键 | 沙箱优先级 |
|---|---|---|---|
| 资金账户余额/资金信息查询 | `getfunds` | `tencent.ad.fundGetUrl` | P1 |
| 代理商与广告主资金划转（含广告主转代理商退款方向） | `fundsTransfer` | `tencent.ad.fundTransferAddUrl` | P0 |
| 钱包间资金划转 | `walletTransfer` | `tencent.ad.walletTransferAddUrl` | P0 |
| 代理商共享钱包列表 | `getAgencyWalletList`（调用点） | `tencent.ad.agencyWalletListGetUrl` | P1 |
| 共享钱包基础信息/余额 | `getWalletBasicInfo`（调用点） | `tencent.ad.getWalletBasicInfoUrl` | P1 |
| 广告主账户列表/信息 | `getAdvertiser`（调用点） | `tencent.ad.getAdvertiserUrl` | P1 |
| 钱包列表、钱包详情 | `getWallet`（调用点） | `tencent.ad.getWalletUrl` | P1 |
| 钱包绑定广告主列表 | `getWalletBindingAdvertiser` | `tencent.ad.getWalletBindingAdvertiserUrl` | P1 |
| 违规处罚列表 | 处罚查询调用点 | `tencent.ad.getPunishmentQuery` | P2 |
| 违规申诉列表 | 申诉查询调用点 | `tencent.ad.getIllegalComplaintUrl` | P2 |
| OAuth 授权获取/刷新 Token | `getAccessToken`、`refreshToken` | `tencent.accessTokenUrl`、`tencent.refreshTokenUrl`（后者映射到 `baseConfig.getTencentRefreshTokenUrl`） | P1 |

> 钱包、资金等配置键与服务调用位置可在 `TencentApiServiceImpl` 中核对；个别方法名与配置字段保持项目原有命名。

## 小红书聚光

Semple 后端实现（同级 `semple-manager-project` 仓库）：[XhsServiceImpl.java](../../semple-manager-project/semple-manager-out/src/main/java/com/semple/manager/out/service/impl/XhsServiceImpl.java)、[XhsSpotLightTransferServiceImpl.java](../../semple-manager-project/semple-manager-common/src/main/java/com/semple/manager/common/service/impl/XhsSpotLightTransferServiceImpl.java)、[BaseConfig.java](../../semple-manager-project/semple-manager-common/src/main/java/com/semple/manager/common/config/BaseConfig.java)。

| 接口/用途 | 方法 | 配置键 | 沙箱优先级 |
|---|---|---|---|
| 获取/刷新 OAuth Token | `authCallBack`、`refreshToken` | `xhs.getTokenUrl`、`xhs.refreshTokenUrl` | P1 |
| 发起转账/退款 | `transfer` | `xhs.transferUrl` | P0 |
| 查询账户/钱包余额 | `queryXhsTransferBalance` | `xhs.xhsBalanceQueryUrl` | P1 |
| 查询转账单详情及处理状态 | `queryTransferDetail`、`queryTransferDetailByWallet` | `xhs.qransferQueryUrl`（代码字段为 `xhsTransferQueryUrl`） | P0 |

以下是 Semple 实际向聚光发送和从聚光响应中读取的 JSON 格式，示例值均为虚构值。四类调用均使用 POST；转账、余额查询、转账详情查询都带 `Content-Type: application/json` 和 `access-token: <access_token>` 请求头。

### 1. 首次获取 / 刷新 OAuth Token

首次获取（`xhs.getTokenUrl`）的请求体：

```json
{"app_id":"123","secret":"demo-secret","auth_code":"demo-code"}
```

刷新（`xhs.refreshTokenUrl`）的请求体：

```json
{"app_id":"123","secret":"demo-secret","refresh_token":"demo-refresh"}
```

首次获取成功时，Semple 读取以下响应字段：

```json
{
  "success": true,
  "data": {
    "app_id": "123",
    "access_token": "demo-access",
    "access_token_expires_in": 7200,
    "refresh_token": "demo-refresh-next",
    "refresh_token_expires_in": 2592000,
    "user_id": "user-001",
    "virtual_seller_id": "agent-001"
  }
}
```

首次获取使用 `user_id` 和 `virtual_seller_id` 更新授权关系；刷新使用相同的 `success` / `data` 结构，但不读取这两个字段。两个有效期字段以秒为单位，Semple 写入缓存时分别减 60 秒。失败响应示例：

```json
{"success":false,"msg":"授权失败"}
```

### 2. 发起转账 / 退款

`transfer` 向 `xhs.transferUrl` 发送请求。充值示例：

```json
{
  "user_id": "user-001",
  "from_wallet": {"virtual_seller_id": "agent-001", "wallet_type": 0},
  "to_wallet": {"virtual_seller_id": "ad-001", "wallet_type": 0},
  "business_no": "biz-001",
  "request_no": "biz-001",
  "amount": "100.00",
  "partTransfer": false
}
```

退款用同一接口，转出方改为广告子账户，转入方改为代理钱包，`user_id` 仍为主账户 ID，不另传退款标记。Semple 将 `business_no` 与 `request_no` 填成同一个值，`amount` 是以元为单位的十进制字符串（接口注释约定两位小数），`partTransfer` 固定为 `false`。两侧使用相同的整数 `wallet_type`：`0` 现金、`1` 授信、`4` 赔付返货。

Semple 可识别的成功响应：

```json
{
  "success": true,
  "data": {
    "transfer_no": "transfer-001",
    "apply_amount": "100.00",
    "actual_amount": "100.00"
  }
}
```

充值和退款调用方都检查这三个 `data` 字段是否非空。充值与单资金类型退款还比较申请金额和实划金额，再查单确认最终状态。发起接口的 `success: true` 不代表 Semple 已确认转账成功；外层 `success: false` 时，转账方法会把 `msg` 转为内部的 `failMsg`。

### 3. 查询账户 / 钱包余额

`queryXhsTransferBalance` 向 `xhs.xhsBalanceQueryUrl` 发送主账户 ID 和待查钱包 ID 数组：

```json
{"user_id":"user-001","virtual_seller_id_list":["ad-001","ad-002"]}
```

Semple 可识别的成功响应（下例展示一个钱包条目）：

```json
{
  "success": true,
  "data": {
    "wallet_balance_list": [
      {
        "virtual_seller_id": "ad-001",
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

Semple 将 `virtual_seller_id` 转为内部字段 `vsellerId`，将三类 `available_balance` 解析为 `BigDecimal`，分别写入 `cashAmount`、`creditGrantingAmount`、`compensationReturnAmount`。`wallet_balance_list` 为空时返回空列表。

### 4. 查询转账单详情及最终状态

`queryTransferDetail` 和 `queryTransferDetailByWallet` 共用 `xhs.qransferQueryUrl`（配置键保留源码拼写），请求与响应相同。退款查单请求示例：

```json
{"user_id":"user-001","virtual_seller_id":"ad-001","request_no":"biz-001"}
```

查单使用发起转账时的 `request_no`，不是聚光返回的 `transfer_no`。Semple 可识别的成功查询响应：

```json
{"success":true,"data":{"status":"SUCCESS"}}
```

`data.status` 识别 `SUCCESS`（转账成功）、`FAIL`（转账失败）、`PROCESSING`（处理中，继续轮询）。按钱包查单的区别在 Semple 内部：先更新单笔资金明细，再根据汇总结果更新整单。

三个资金接口的业务失败响应示例：

```json
{"success":false,"code":40001,"msg":"失败原因","request_id":"req-001"}
```

Semple 先判断外层 `success`。对查单来说，外层 `success: false` 表示本次查询失败，不等于查询成功后返回 `data.status: "FAIL"`。

**沙箱覆盖：** 当前 platform-sandbox 模拟首次获取 / 刷新 Token、发起转账 / 退款、[查询账户与钱包余额](../README.md#查询账户与钱包余额)及[转账查单](../README.md#查询转账状态)。沙箱查单只确认已入账的 `SUCCESS`，未查到匹配流水时返回查询失败，不模拟 `FAIL` 或 `PROCESSING`。以上格式按源码核对，未调用真实聚光平台。

## 巨量引擎：广告、千川及钱包

普通广告/千川与钱包使用不同接口组；钱包资金接口也是巨量接口的一部分。主要实现入口：[OceanAdApiAbstractServiceImpl.java](../semple-manager-common/src/main/java/com/semple/manager/common/service/impl/OceanAdApiAbstractServiceImpl.java)、[OceanQianchuanAbstractServiceImpl.java](../semple-manager-common/src/main/java/com/semple/manager/common/service/impl/OceanQianchuanAbstractServiceImpl.java)、[OceanTransferServiceImpl.java](../semple-manager-common/src/main/java/com/semple/manager/common/service/impl/OceanTransferServiceImpl.java)、[OceanWalletServiceImpl.java](../semple-manager-common/src/main/java/com/semple/manager/common/service/impl/OceanWalletServiceImpl.java)。配置字段见 [BaseConfig.java](../semple-manager-common/src/main/java/com/semple/manager/common/config/BaseConfig.java) 与 `OceanAdConfig.java`。

| 产品/接口用途 | 方法或调用入口 | 配置键/URL 来源 | 沙箱优先级 |
|---|---|---|---|
| 巨量广告 OAuth Token 获取、刷新 | `getAccessToken`、`refreshToken` | `ocean.ad.accessTokenUrl`、`ocean.ad.refreshTokenUrl` | P1 |
| 巨量千川 OAuth Token 获取、刷新 | `getAccessToken`、`refreshToken` | `ocean.qianchuan.accessTokenUrl`、`ocean.qianchuan.refreshTokenUrl` | P1 |
| 巨量广告获取可转/转账资金信息 | `getTransferFund` | `ocean.ad.getTransferFundUrl` | P1 |
| 巨量广告代理转账/退款发起 | `OceanTransferServiceImpl.createTransfer`、`OceanAdApiAbstractServiceImpl.createTransfer` | `ocean.ad.createTransferUrl`；部分流程使用 `ocean.ad.rechargeUrl` / `ocean.ad.refundUrl` | P0 |
| 巨量广告查询最大可转余额 | `queryCanTransferBlance` | `ocean.ad.querycanTransferBalanceUrl`（字段：`oceanAdQueryCanTransferBalanceUrl`） | P0 |
| 巨量广告查询转账结果/详情 | `queryTransferDetail`、重试查询 | `ocean.ad.queryTransferDetailUrl` | P0 |
| 巨量广告查询账户转账余额 | `queryTransferBalance` | `ocean.ad.queryTransferBalance` | P1 |
| 巨量千川查询账户钱包/余额 | `getAccountWallet`、`checkAccountBalance` | `ocean.qianchuan.getAccountWalletUrl`、`ocean.qianchuan.getAccountBalanceUrl` | P1 |
| 巨量千川查询可转余额 | `queryTransferBalance` | `ocean.qianchuan.queryTransferBalance` | P0 |
| 巨量千川代理转账发起、查询转账详情 | 转账服务与查询调用点 | `ocean.qianchuan.createTransferUrl`、`ocean.qianchuan.queryTransferDetailUrl` | P0 |
| 巨量千川方舟充值转账：创建序号、提交 | 方舟资金转账调用点 | `ocean.qianchuan.fundTransferSeqCreateUrl`、`ocean.qianchuan.fundTransferSeqCommitUrl` | P0 |
| 巨量千川方舟退款转账：创建序号、提交 | 方舟退款调用点 | `ocean.qianchuan.refundTransferSeqCreateUrl`、`ocean.qianchuan.refundTransferSeqCommitUrl` | P0 |
| 钱包 ID 列表、主钱包/子钱包/钱包关联关系 | `getWalletIdList`、`getMainWalletInfo`、`getWalletInfoList`、`getWalletAccountRelationList` | `ocean.getWalletIdsUrl`、`ocean.getMainWalletInfoUrl`、`ocean.getWalletInfoUrl`、`ocean.getWalletRelationUrl` | P1 |
| 资金共享钱包可转余额查询 | `queryCanTransferBlance`（钱包版） | `ocean.getWalletTransferCanTransferBalanceUrl` | P0 |
| 资金共享钱包发起转账/退款 | `OceanWalletServiceImpl.createTransfer` | `ocean.getCreateWalletTransferUrl` | P0 |
| 资金共享钱包查询转账单详情 | `queryWalletTransferDetail`、重试查询 | `ocean.getWalletTransferDetailUrl` | P0 |
| 资金共享钱包余额查询 | `getWalletBalance` | `ocean.getWalletBalanceUrl` | P1 |
| 广告主账户信息、公开信息、代理商信息 | 账户信息服务调用点 | `ocean.ad.getAccountInfoUrl`、`ocean.ad.queryAdvertiserInfoUrl`、`ocean.getAdvertiserPublicInfoUrl`；另有 `ocean.ad.getAgentInfoUrl` | P1 |
| 广告计划/项目/推广列表 | 广告计划服务调用点 | `ocean.ad.adPlanUrl`、`ocean.ad.projectListUrl`、`ocean.ad.promotionListUrl` | P2 |
| 广告消耗报告、操作日志 | 报表/工具服务调用点 | `ocean.consumeReportUrl`、`ocean.ad.logQueryUrl` | P2 |
| 千川计划、创意列表 | 千川计划服务调用点 | `ocean.qianchuan.acctAdListUrl`、`ocean.qianchuan.getCampaignListUrl`、`ocean.qianchuan.getCreativeListUrl` | P2 |
| 素材上传、素材预审/删除 | 素材服务调用点 | `ocean.videoMaterialUploadUrl`、`ocean.openMaterialAuditUrl`、广告/千川图片视频上传和删除 URL | P2 |
| 行业、账户违规/评分、风险推广查询与素材管理 | `OceanToolsServiceImpl`、`OceanPromotionServiceImpl` 等 | `ocean.getIndustryListUrl`、`OceanAdConfig` 中 `getIndustryListUrl` / `getScoreTotalUrl` / `getScoreViolationEventUrl` / `getRiskPromotionListUrl` / `updatePromotionStatusUrl` / `deletePromotionMaterialUrl` | P2 |

## 沙箱首批覆盖建议

优先模拟上述标记为 P0 的资金接口，并让同一业务请求号具备幂等性。余额查询、转账发起、结果查询要能组合出成功、余额不足、平台拒绝、超时后实际成功但客户端未收到响应、重复提交等情形。测试环境应显式路由至 Mock，不可在 Mock 异常时回退到生产 URL。

## 范围与核对说明

- 本清单以 Java 源码中被调用的 HTTP 接口、配置字段和服务实现为依据，不等于从平台 SDK/全部应用权限导出的全量目录；动态 URL 的具体 HTTP 路径需在对应环境配置中核实。
- 同一个转账详情接口可能在首次轮询及重试中重复调用，表中合并列示。
- 平台回调是平台到本项目的入站接口，不属于本次“项目调用平台”的出站接口清单。
- 不包含其他第三方/内部平台 API；本次按当前讨论列出腾讯广告、小红书聚光、巨量广告/千川。
