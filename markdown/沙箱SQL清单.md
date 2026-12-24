# xhs_account

| 字段 | 类型 | 注释 | 备注 |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | 账户内部 ID | 非空，自增主键。 |
| `main_account_id` | `BIGINT UNSIGNED` | 所属主账户的内部 ID，主账户为空 | 迁移新增；可空，普通索引，自关联外键指向 `xhs_account.id`，`ON DELETE RESTRICT`、`ON UPDATE RESTRICT`；迁移不回填存量归属。 |
| `user_id` | `VARCHAR(64)` | 平台调用方主账户 ID | 可空，唯一键。 |
| `virtual_seller_id` | `VARCHAR(64)` | 平台钱包定位用的账户 ID | 可空，唯一键。 |
| `name` | `VARCHAR(128)` | 账户名称 | 非空。 |
| `status` | `TINYINT UNSIGNED` | 0 停用，1 启用 | 非空，默认 `1`，仅允许 `0`、`1`。 |

# xhs_wallet

| 字段 | 类型 | 注释 | 备注 |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | 钱包内部 ID | 非空，自增主键。 |
| `account_id` | `BIGINT UNSIGNED` | 钱包所属账户的内部 ID | 非空，外键指向 `xhs_account.id`，唯一键；每个账户最多一个钱包。 |
| `status` | `TINYINT UNSIGNED` | 0 停用，1 启用 | 非空，默认 `1`，仅允许 `0`、`1`。 |

# xhs_wallet_balance

| 字段 | 类型 | 注释 | 备注 |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | 余额记录 ID | 非空，自增主键。 |
| `wallet_id` | `BIGINT UNSIGNED` | 所属钱包 ID | 非空，外键指向 `xhs_wallet.id`；与 `wallet_type` 组成唯一键。 |
| `wallet_type` | `TINYINT UNSIGNED` | 0 现金，1 授信，4 赔付返货 | 非空，仅允许 `0`、`1`、`4`；与 `wallet_id` 组成唯一键。 |
| `balance` | `DECIMAL(20, 6)` | 该资金类型的余额 | 非空，默认 `0`。 |
| `updated_at` | `DATETIME(6)` | 最近更新时间 | 非空，默认 `CURRENT_TIMESTAMP(6)`，更新时自动刷新。 |

# xhs_wallet_ledger

| 字段 | 类型 | 注释 | 备注 |
|---|---|---|---|
| `id` | `BIGINT UNSIGNED` | 流水记录 ID | 非空，自增主键。 |
| `transfer_no` | `VARCHAR(64)` | 沙箱转账单号，转入和转出流水共用 | 非空；与 `direction` 组成唯一键。 |
| `caller_account_id` | `BIGINT UNSIGNED` | 发起方账户内部 ID，不要求等于转出钱包所属账户 | 非空，外键指向 `xhs_account.id`；与 `request_no`、`direction` 组成唯一键。 |
| `business_no` | `VARCHAR(64)` | 调用方业务单号 | 非空。 |
| `request_no` | `VARCHAR(64)` | 调用方请求单号 | 非空；与 `caller_account_id`、`direction` 组成唯一键。 |
| `balance_id` | `BIGINT UNSIGNED` | 对应的余额记录 ID | 非空，外键指向 `xhs_wallet_balance.id`；`(balance_id, created_at, id)` 为普通索引。 |
| `direction` | `VARCHAR(3)` | OUT 转出，IN 转入 | 非空，仅允许 `OUT`、`IN`。 |
| `amount` | `DECIMAL(20, 6)` | 正数，方向由 direction 指定 | 非空，必须大于 `0`。 |
| `balance_before` | `DECIMAL(20, 6)` | 记账前余额 | 非空。 |
| `balance_after` | `DECIMAL(20, 6)` | 记账后余额 | 非空；`OUT` 时等于记账前余额减金额，`IN` 时等于记账前余额加金额。 |
| `created_at` | `DATETIME(6)` | 流水创建时间 | 非空，默认 `CURRENT_TIMESTAMP(6)`。 |
