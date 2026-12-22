-- 小红书沙箱：为已有的 xhs_account 添加主子账户归属（MySQL 8.0.16+）。
-- 先选中目标沙箱库，确认已执行 xhs_wallet_schema.sql。本脚本只执行一次。
-- 仅变更 xhs_account 的表结构，不回填数据，不变更钱包、余额或流水表。

ALTER TABLE xhs_account
    ADD COLUMN main_account_id BIGINT UNSIGNED NULL
        COMMENT '所属主账户的内部 ID，主账户为空' AFTER id,
    ADD KEY idx_xhs_account_main_account_id (main_account_id),
    ADD CONSTRAINT fk_xhs_account_main_account
        FOREIGN KEY (main_account_id) REFERENCES xhs_account (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

-- 存量账户的新字段都为 NULL。只有按确认的归属回填后，才能用 NULL 判断是否为主账户。
-- 自关联外键仅保证被引用的账户存在；开户及回填须保证子账户不指向自己或其他子账户。
-- 本次保留 virtual_seller_id 可空；补齐存量数据后，再单独收紧非空约束。

-- 回填后可执行以下只读查询，核对账户角色、归属和钱包是否有异常：
-- SELECT a.id, a.main_account_id, a.user_id, a.virtual_seller_id, w.id AS wallet_id
-- FROM xhs_account AS a
-- LEFT JOIN xhs_account AS m ON m.id = a.main_account_id
-- LEFT JOIN xhs_wallet AS w ON w.account_id = a.id
-- WHERE (a.main_account_id IS NULL AND a.user_id IS NULL)
--    OR (a.main_account_id IS NOT NULL
--        AND (a.user_id IS NOT NULL OR m.user_id IS NULL OR m.main_account_id IS NOT NULL))
--    OR a.virtual_seller_id IS NULL
--    OR w.id IS NULL;
