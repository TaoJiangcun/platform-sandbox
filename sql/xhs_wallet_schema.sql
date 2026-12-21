-- 小红书沙箱钱包表结构。MySQL 8.0.16+（需要执行 CHECK 约束）。
-- 运行前选择沙箱数据库；脚本不创建数据库，也不覆盖已有表。

CREATE TABLE xhs_account (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id VARCHAR(64) NULL COMMENT '平台调用方主账户 ID',
    virtual_seller_id VARCHAR(64) NULL COMMENT '平台钱包定位用的账户 ID',
    name VARCHAR(128) NOT NULL,
    status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '0 停用，1 启用',
    PRIMARY KEY (id),
    UNIQUE KEY uk_xhs_account_user_id (user_id),
    UNIQUE KEY uk_xhs_account_virtual_seller_id (virtual_seller_id),
    CONSTRAINT ck_xhs_account_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs COMMENT='小红书沙箱账户';

CREATE TABLE xhs_wallet (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    account_id BIGINT UNSIGNED NOT NULL,
    status TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '0 停用，1 启用',
    PRIMARY KEY (id),
    UNIQUE KEY uk_xhs_wallet_account (account_id),
    CONSTRAINT fk_xhs_wallet_account FOREIGN KEY (account_id) REFERENCES xhs_account (id),
    CONSTRAINT ck_xhs_wallet_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs COMMENT='小红书沙箱钱包';

CREATE TABLE xhs_wallet_balance (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    wallet_id BIGINT UNSIGNED NOT NULL,
    wallet_type TINYINT UNSIGNED NOT NULL COMMENT '0 现金，1 授信，4 赔付返货',
    balance DECIMAL(20, 6) NOT NULL DEFAULT 0,
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uk_xhs_wallet_balance_type (wallet_id, wallet_type),
    CONSTRAINT fk_xhs_wallet_balance_wallet FOREIGN KEY (wallet_id) REFERENCES xhs_wallet (id),
    CONSTRAINT ck_xhs_wallet_balance_type CHECK (wallet_type IN (0, 1, 4))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs COMMENT='按资金类型独立记账的钱包余额';

-- 应用在同一事务内更新两侧余额并写入共用 transfer_no 的 OUT/IN 流水。
-- 唯一键防止同一请求重复记账；事务负责保证两条流水同时存在。
CREATE TABLE xhs_wallet_ledger (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    transfer_no VARCHAR(64) NOT NULL COMMENT '沙箱转账单号，转入和转出流水共用',
    caller_account_id BIGINT UNSIGNED NOT NULL COMMENT '发起方账户内部 ID，不要求等于转出钱包所属账户',
    business_no VARCHAR(64) NOT NULL COMMENT '调用方业务单号',
    request_no VARCHAR(64) NOT NULL COMMENT '调用方请求单号',
    balance_id BIGINT UNSIGNED NOT NULL,
    direction VARCHAR(3) NOT NULL COMMENT 'OUT 转出，IN 转入',
    amount DECIMAL(20, 6) NOT NULL COMMENT '正数，方向由 direction 指定',
    balance_before DECIMAL(20, 6) NOT NULL,
    balance_after DECIMAL(20, 6) NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uk_xhs_wallet_ledger_request (caller_account_id, request_no, direction),
    UNIQUE KEY uk_xhs_wallet_ledger_transfer (transfer_no, direction),
    KEY idx_xhs_wallet_ledger_balance_time (balance_id, created_at, id),
    CONSTRAINT fk_xhs_wallet_ledger_caller FOREIGN KEY (caller_account_id) REFERENCES xhs_account (id),
    CONSTRAINT fk_xhs_wallet_ledger_balance FOREIGN KEY (balance_id) REFERENCES xhs_wallet_balance (id),
    CONSTRAINT ck_xhs_wallet_ledger_direction CHECK (direction IN ('OUT', 'IN')),
    CONSTRAINT ck_xhs_wallet_ledger_amount CHECK (amount > 0),
    CONSTRAINT ck_xhs_wallet_ledger_delta CHECK (
        (direction = 'OUT' AND balance_after = balance_before - amount)
        OR (direction = 'IN' AND balance_after = balance_before + amount)
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_as_cs COMMENT='钱包余额变动流水';
