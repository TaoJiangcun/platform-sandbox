/*
 Navicat Premium Dump SQL

 Source Server         : semple-test
 Source Server Type    : MySQL
 Source Server Version : 80400 (8.4.0)
 Source Host           : 10.1.3.31:3306
 Source Schema         : semple_manager

 Target Server Type    : MySQL
 Target Server Version : 80400 (8.4.0)
 File Encoding         : 65001

 Date: 22/12/2026 18:19:51
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for account
-- ----------------------------
DROP TABLE IF EXISTS `account`;
CREATE TABLE `account`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '账户主键',
  `company_id` bigint NOT NULL COMMENT '公司主键（多租户隔离）',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户类型，22 类之一（v3.5 §2.2）',
  `owner` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属主体 customer/our/platform/partner/system（编码待确认 G-8）',
  `balance` bigint NOT NULL DEFAULT 0 COMMENT '余额（分）。我方推导余额，仅记账引擎可改',
  `frozen` bigint NOT NULL DEFAULT 0 COMMENT '冻结金额（分），正数。备款：frozen ≤ balance；已用授信：冻结中的额度，与 balance 无关',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '客户主键，客户侧才有值',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金池 public=对公 / private=对私（D-06）。仅客户侧四类账户有值',
  `agent_id` bigint NOT NULL DEFAULT 0 COMMENT '代理商主键，平台侧、合作方侧才有值；0 = 全局',
  `platform_account_id` bigint NULL DEFAULT NULL COMMENT '平台账户主键，指向 platform_account 行；平台侧账户必须有值（INV-13）',
  `bank_account_id` bigint NULL DEFAULT NULL COMMENT '银行账户主键，对公银行账户才有值',
  `scope_key` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci GENERATED ALWAYS AS (concat_ws(_utf8mb4':',`company_id`,`account_type`,`agent_id`,ifnull(`customer_id`,0),ifnull(`pool_type`,_utf8mb4'0'),ifnull(`platform_account_id`,0),ifnull(`bank_account_id`,0))) STORED COMMENT '唯一键范围（工作流 §4）' NOT NULL,
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁，作 FOR UPDATE 的兜底校验（D-08）',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active' COMMENT 'active 正常 / disabled 已停用：余额与冻结都为 0 才能停用；停用后不参与记账、冻结与台账汇总，流水保留，可恢复',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_account_scope`(`scope_key` ASC) USING BTREE,
  INDEX `idx_account_customer`(`company_id` ASC, `customer_id` ASC) USING BTREE,
  INDEX `idx_account_platform`(`platform_account_id` ASC) USING BTREE,
  INDEX `idx_account_bank`(`bank_account_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 283 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '我方账户（记账引擎唯一写入口）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for account_bak_20261210
-- ----------------------------
DROP TABLE IF EXISTS `account_bak_20261210`;
CREATE TABLE `account_bak_20261210`  (
  `id` bigint NOT NULL DEFAULT 0 COMMENT '账户主键',
  `company_id` bigint NOT NULL COMMENT '公司主键（多租户隔离）',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户类型，22 类之一（v3.5 §2.2）',
  `owner` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属主体 customer/our/platform/partner/system（编码待确认 G-8）',
  `balance` bigint NOT NULL DEFAULT 0 COMMENT '余额（分）。我方推导余额，仅记账引擎可改',
  `frozen` bigint NOT NULL DEFAULT 0 COMMENT '冻结金额（分），正数。备款：frozen ≤ balance；已用授信：冻结中的额度，与 balance 无关',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '客户主键，客户侧才有值',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金池 public=对公 / private=对私（D-06）。仅客户侧四类账户有值',
  `agent_id` bigint NOT NULL DEFAULT 0 COMMENT '代理商主键，平台侧、合作方侧才有值；0 = 全局',
  `platform_account_id` bigint NULL DEFAULT NULL COMMENT '平台账户主键，指向 platform_account 行；平台侧账户必须有值（INV-13）',
  `bank_account_id` bigint NULL DEFAULT NULL COMMENT '银行账户主键，对公银行账户才有值',
  `scope_key` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '唯一键范围（工作流 §4）',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁，作 FOR UPDATE 的兜底校验（D-08）',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active' COMMENT 'active 正常 / disabled 已停用：余额与冻结都为 0 才能停用；停用后不参与记账、冻结与台账汇总，流水保留，可恢复',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for account_journal
-- ----------------------------
DROP TABLE IF EXISTS `account_journal`;
CREATE TABLE `account_journal`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '流水主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `account_id` bigint NOT NULL COMMENT '指向 account 行',
  `transaction_type` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类型，与模板一致',
  `transaction_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '业务交易标识（字符串，D-05）；来源表由 transaction_type 决定（D-13）',
  `entry_no` int NOT NULL COMMENT '分录腿序号，允许因可选腿缺席而跳号',
  `debit_amount` bigint NOT NULL DEFAULT 0 COMMENT '借方金额（分），正数',
  `credit_amount` bigint NOT NULL DEFAULT 0 COMMENT '贷方金额（分），正数',
  `balance_after` bigint NOT NULL COMMENT '记完这笔后的账户余额（分），供事后重算校验',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '冗余维度：客户主键',
  `ad_account_id` bigint NULL DEFAULT NULL COMMENT '冗余维度：广告账户主键',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '冗余维度：资金池，仅池可知的分录有值',
  `platform_fund_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '冗余维度：平台资金类型原始码',
  `template_version` int NOT NULL COMMENT '模板版本（总纲 1.3，一期即写入）',
  `accounting_date` date NULL DEFAULT NULL COMMENT '会计日期（总纲 1.3，一期即写入，二期启用）',
  `accounting_period` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '会计期间 YYYY-MM（总纲 1.3，一期即写入，二期启用）',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作人：人工操作记用户名，系统自动动作记 system；仅审计，迁移数据为空',
  `business_date` date NULL DEFAULT NULL COMMENT '业务发生日（v3.5 §7.1）：与 created_at（入账时间）分离，会计期间按它归期；历史行为空',
  `note` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注（v3.5 §7.1）：业务摘要 / 冲销原因；仅审计',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_journal_idem`(`company_id` ASC, `transaction_type` ASC, `transaction_id` ASC, `entry_no` ASC) USING BTREE,
  INDEX `idx_journal_account`(`account_id` ASC, `id` ASC) USING BTREE,
  INDEX `idx_journal_customer`(`company_id` ASC, `customer_id` ASC) USING BTREE,
  INDEX `idx_journal_ad_account`(`ad_account_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 216 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '账户流水（只增不改）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for account_penalty
-- ----------------------------
DROP TABLE IF EXISTS `account_penalty`;
CREATE TABLE `account_penalty`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '巨量广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '账户名称',
  `consumption_amount` decimal(13, 2) NOT NULL COMMENT '消耗金额',
  `penalty_multi` decimal(6, 2) NOT NULL COMMENT '扣罚倍数',
  `rebate_policy` decimal(6, 2) NOT NULL COMMENT '返点政策',
  `fine` decimal(13, 2) NULL DEFAULT NULL COMMENT '罚金',
  `cust_reserve_acct_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '资金账户id',
  `voucher` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '凭证',
  `remark` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  `approval_status` int NOT NULL DEFAULT 1 COMMENT '审批状态 1.审批中，2.已拒绝，3.已通过',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '账户扣罚' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for account_type
-- ----------------------------
DROP TABLE IF EXISTS `account_type`;
CREATE TABLE `account_type`  (
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '账户类型编码',
  `account_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '账户类型名称',
  `business_role` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'internal' COMMENT '业务角色：customer 客户，agent1 一代，agent2 二代，bank 银行，clearing 清算过渡，income 收入，cost 成本，internal 内部',
  `subject_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '默认会计科目编码',
  `accounting_attribute` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '会计属性：asset 资产，liability 负债，common 共同，income 收入，expense 损益-成本；引擎不识别其它取值',
  `allow_negative` tinyint NOT NULL DEFAULT 0 COMMENT '是否允许负余额',
  `sort_no` int NOT NULL DEFAULT 0 COMMENT '排序号',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'enabled' COMMENT '状态：enabled 启用，disabled 停用',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`account_type`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '账户类型字典' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for account_violation_details
-- ----------------------------
DROP TABLE IF EXISTS `account_violation_details`;
CREATE TABLE `account_violation_details`  (
  `id` bigint NOT NULL,
  `event_id` bigint NOT NULL COMMENT '违规单Id',
  `ad_id` bigint NOT NULL COMMENT '广告id',
  `material_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材id',
  `material_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '违规素材链接',
  `material_url_update_time` datetime NULL DEFAULT NULL COMMENT '素材url跟更新时间',
  `material_filename` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材文件名称',
  `illegal_type` int NOT NULL COMMENT '违规类型',
  `status` int NULL DEFAULT NULL COMMENT '申述状态',
  `reason` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '违规原因',
  `violation_evidence_img` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '违规证据截图',
  `score` int NULL DEFAULT NULL COMMENT '扣除分值',
  `push_time` datetime NULL DEFAULT NULL,
  `remarks` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  `advertiser_id` bigint NOT NULL COMMENT '广告主id',
  `corporate_id` bigint NULL DEFAULT NULL,
  `agent_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '账户违规明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for acct_type_class_info
-- ----------------------------
DROP TABLE IF EXISTS `acct_type_class_info`;
CREATE TABLE `acct_type_class_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `platform_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '平台id',
  `acct_type_class_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '账户分类类型名称',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '账户分类类型表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for acct_type_info
-- ----------------------------
DROP TABLE IF EXISTS `acct_type_info`;
CREATE TABLE `acct_type_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户id',
  `acct_class_type_id` bigint NOT NULL COMMENT '账户分了类型id',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `fixed_acct_id` bigint NULL DEFAULT NULL COMMENT '锚定账户',
  `fixed_acct_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '锚定账户名称',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 33 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '账户分类' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for acct_type_rule_info
-- ----------------------------
DROP TABLE IF EXISTS `acct_type_rule_info`;
CREATE TABLE `acct_type_rule_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `acct_type_id` bigint NOT NULL COMMENT '账户分类id',
  `rule_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '规则名称',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'PENDING_ACTIVATION' COMMENT '生效状态码',
  `immediate_effective_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '生效类型码',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '失效时间',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 51 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '账户分类规则表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advances_approval
-- ----------------------------
DROP TABLE IF EXISTS `advances_approval`;
CREATE TABLE `advances_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '申请人',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '垫款客户',
  `effective_type` int NOT NULL DEFAULT 1 COMMENT '1.立即生效，2.指定时间',
  `effective_time` datetime NULL DEFAULT NULL,
  `reserve_acct_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '备款账户',
  `advances_type` int NOT NULL,
  `amount` decimal(11, 2) NULL DEFAULT 0.00 COMMENT '垫款金额',
  `return_time_type` int NULL DEFAULT NULL COMMENT '回款时间类型',
  `return_time` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '回款时间',
  `expected_payment_time` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '应回款时间',
  `no_advance_type` int NULL DEFAULT NULL COMMENT '非垫款时间类型 1.按月（默认）2.按周',
  `no_advance_time` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '非垫款时间',
  `files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '附件列表',
  `cust_liaison` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户联系人',
  `phone_number` varchar(18) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '联系电话',
  `company_name` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '主体名称',
  `collection_type` int NOT NULL DEFAULT 1 COMMENT '回款统计类型',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批编号',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `start_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `advances_status` int NULL DEFAULT NULL COMMENT '垫款状态',
  `next_task_time` datetime NULL DEFAULT NULL COMMENT '下一次任务执行时间',
  `remark` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 198 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '垫款申请记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advances_delay_approval
-- ----------------------------
DROP TABLE IF EXISTS `advances_delay_approval`;
CREATE TABLE `advances_delay_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `advances_id` bigint NOT NULL COMMENT '关联垫款申请记录id',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '申请人',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `reserve_acct_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `used_amount` decimal(11, 2) NOT NULL,
  `add_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '增加垫款金额',
  `delay_return_time` datetime NULL DEFAULT NULL COMMENT '延迟回款时间',
  `return_time` datetime NULL DEFAULT NULL COMMENT '应回款时间',
  `des` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '延迟原因',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批状态',
  `status` int NULL DEFAULT NULL COMMENT '1.生效中,2已失效',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 27 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '垫款延期申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advances_status_record
-- ----------------------------
DROP TABLE IF EXISTS `advances_status_record`;
CREATE TABLE `advances_status_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `advances_id` bigint NOT NULL COMMENT '垫款记录id',
  `history_advances_status` int NOT NULL COMMENT '历史垫款状态',
  `new_advances_status` int NOT NULL COMMENT '新垫款状态',
  `operation_because` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '操作原因',
  `remark` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `return_time` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '应回款时间',
  `used_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '已垫款金额',
  `return_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '已回款金额',
  `not_return_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '未回款金额',
  `delay_return_time` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '延迟垫款回款时间',
  `end_time` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '规则结束时间',
  `add_advances_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '增加垫款金额',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 195 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '垫款状态变更记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advances_type
-- ----------------------------
DROP TABLE IF EXISTS `advances_type`;
CREATE TABLE `advances_type`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `desc` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '类型描述',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '垫款类型' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advertiser_acct_edit_record
-- ----------------------------
DROP TABLE IF EXISTS `advertiser_acct_edit_record`;
CREATE TABLE `advertiser_acct_edit_record`  (
  `id` bigint NOT NULL,
  `agent_id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `edit_content` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '编辑内容',
  `edit_total` int NOT NULL DEFAULT 0 COMMENT '编辑总数',
  `status` int NOT NULL DEFAULT 1 COMMENT '任务状态 1.进行中，2已完成',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '广告账户编辑记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advertiser_acct_edit_record_detail
-- ----------------------------
DROP TABLE IF EXISTS `advertiser_acct_edit_record_detail`;
CREATE TABLE `advertiser_acct_edit_record_detail`  (
  `id` bigint NOT NULL,
  `advertiser_acct_edit_record_id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '广告账户名称',
  `before_first_industry_id` bigint NULL DEFAULT NULL COMMENT '更新前一级分类',
  `before_second_industry_id` bigint NULL DEFAULT NULL COMMENT '更新前二级分类',
  `before_cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新前客户ID',
  `before_system_tag_id` bigint NULL DEFAULT NULL COMMENT '更新前系统标签'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '广告账户编辑记录详情表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advertiser_acct_info
-- ----------------------------
DROP TABLE IF EXISTS `advertiser_acct_info`;
CREATE TABLE `advertiser_acct_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户名称',
  `advertiser_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户主体',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '账户id',
  `plaftorm_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '运营平台',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `ocean_advertiser_status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '巨量账户状态',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `distribution_mode_id` bigint NULL DEFAULT NULL COMMENT '投放形式',
  `first_industry_id` bigint NULL DEFAULT NULL COMMENT '一级分类',
  `second_industry_id` bigint NULL DEFAULT NULL COMMENT '二级分类',
  `acct_status` int NULL DEFAULT 1 COMMENT '账户状态 1，启用 2，禁用 3.已转户',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2131219406276558855 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '广告账户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advertiser_acct_rebate_info
-- ----------------------------
DROP TABLE IF EXISTS `advertiser_acct_rebate_info`;
CREATE TABLE `advertiser_acct_rebate_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `adv_acct_id` bigint NOT NULL COMMENT '广告账户记录id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户名称',
  `advertiser_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户主体',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '账户id',
  `plaftorm_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '运营平台',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类',
  `acct_type_rule_id` bigint NULL DEFAULT NULL COMMENT '账户分类规则',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `distribution_mode_id` bigint NULL DEFAULT NULL COMMENT '投放形式',
  `industry_class_info_id` bigint NULL DEFAULT NULL COMMENT '行业分类信息id',
  `first_industry_id` bigint NULL DEFAULT NULL COMMENT '一级分类',
  `second_industry_id` bigint NULL DEFAULT NULL COMMENT '二级分类',
  `rebate_id` bigint NULL DEFAULT NULL COMMENT '返点id',
  `rebate_type_id` bigint NULL DEFAULT NULL COMMENT '返点类型',
  `public_policy` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对公政策',
  `public_after` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对公后返',
  `private_policy` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对私后返',
  `private_after` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对私后返',
  `end_time` datetime NULL DEFAULT NULL COMMENT '返点结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（返点生效时间）',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1948640828951273536 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '广告账户返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advertiser_acct_transfer_record
-- ----------------------------
DROP TABLE IF EXISTS `advertiser_acct_transfer_record`;
CREATE TABLE `advertiser_acct_transfer_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '账户id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `transfer_type` int NULL DEFAULT NULL COMMENT '转户类型1.转出 2 转入',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2011253166837231621 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '广告账户转户记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for advertiser_video_material
-- ----------------------------
DROP TABLE IF EXISTS `advertiser_video_material`;
CREATE TABLE `advertiser_video_material`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户类型id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商id',
  `video_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频id',
  `material_id` bigint NULL DEFAULT NULL COMMENT '素材id',
  `duration` decimal(5, 2) NULL DEFAULT NULL COMMENT '视频时长',
  `file_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材的文件名',
  `format` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '视频格式',
  `signature` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频md5值',
  `width` int NULL DEFAULT NULL COMMENT '视频宽度',
  `height` int NULL DEFAULT NULL COMMENT '视频高度',
  `labels` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频标签',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频地址',
  `poster_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频首帧截图地址',
  `stat_cost` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '累计消耗',
  `click_cnt` bigint NULL DEFAULT NULL COMMENT '累计点击次数',
  `attribution_convert_cnt` bigint NULL DEFAULT NULL COMMENT '转化数',
  `attribution_conversion_rate` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '转化率',
  `start_time` bigint NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` bigint NULL DEFAULT NULL COMMENT '截止时间',
  `deleted` int NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '广告账户视频素材' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for after_point_application
-- ----------------------------
DROP TABLE IF EXISTS `after_point_application`;
CREATE TABLE `after_point_application`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `platform_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `settlement_start_day` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '结算开始日期',
  `settlement_end_day` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '结算结束日期',
  `cust_ids` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户id列表',
  `pay_account_id` bigint NULL DEFAULT NULL COMMENT '打款账户ID',
  `pay_bank_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '打款银行卡号',
  `pay_bank_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `total_consume` decimal(14, 2) NULL DEFAULT NULL COMMENT '合计消耗',
  `after_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '后返政策',
  `after_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '后返金额',
  `voucher` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '凭证',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `payment_method` tinyint(1) NULL DEFAULT NULL COMMENT '结算方式（1：直接打款  2：存入备款）',
  `reserve_acct_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户id',
  `point` decimal(14, 2) NULL DEFAULT NULL COMMENT '税点',
  `approval_code` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审核编码',
  `approval_status_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审核状态编码',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后返申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for after_point_application_receive_info
-- ----------------------------
DROP TABLE IF EXISTS `after_point_application_receive_info`;
CREATE TABLE `after_point_application_receive_info`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `relation_id` bigint NULL DEFAULT NULL COMMENT '关联后返申请id',
  `receipt_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收款人',
  `bank_card_num` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收款账号',
  `opening_bank` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户银行',
  `amount` decimal(10, 2) NULL DEFAULT NULL COMMENT '收款金额',
  `point` decimal(10, 2) NULL DEFAULT NULL COMMENT '税点',
  `invoice_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '发票',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '后返申请_收款信息' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_chat_memory
-- ----------------------------
DROP TABLE IF EXISTS `agent_chat_memory`;
CREATE TABLE `agent_chat_memory`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `conversation_id` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `sort_no` int NOT NULL,
  `message_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `metadata_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_agent_chat_memory_conversation`(`conversation_id` ASC, `sort_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'agent会话记忆' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_config_info
-- ----------------------------
DROP TABLE IF EXISTS `agent_config_info`;
CREATE TABLE `agent_config_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `agent_id` bigint NOT NULL COMMENT '代理商id',
  `config_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '配置类型',
  `config` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '配置信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 147 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '代理商配置信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_document_ingestion
-- ----------------------------
DROP TABLE IF EXISTS `agent_document_ingestion`;
CREATE TABLE `agent_document_ingestion`  (
  `source_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `source_hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `doc_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `chunk_count` int NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`source_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'agent知识库文档' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_feishu_message_log
-- ----------------------------
DROP TABLE IF EXISTS `agent_feishu_message_log`;
CREATE TABLE `agent_feishu_message_log`  (
  `message_id` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `event_id` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `chat_id` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `request_body` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `reply_content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `error_message` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`message_id`) USING BTREE,
  INDEX `idx_agent_feishu_message_log_chat`(`chat_id` ASC, `created_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'agent飞书消息记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_group_info
-- ----------------------------
DROP TABLE IF EXISTS `agent_group_info`;
CREATE TABLE `agent_group_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商id',
  `message_platform_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '消息平台id',
  `group_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群名称',
  `group_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群id',
  `client_id` int NULL DEFAULT NULL,
  `wechat_user_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '绑定群企微用户id',
  `guid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '实例id',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '代理商绑定的客户群信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_info
-- ----------------------------
DROP TABLE IF EXISTS `agent_info`;
CREATE TABLE `agent_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `agent_type` int NOT NULL DEFAULT 1 COMMENT '代理商类型 1.一级代理商 2. 二级代理商',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '代理商全称',
  `short_name` varchar(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '简称',
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `platform_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '营销平台',
  `respon_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台负责人',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1922499432248246339 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '代理商表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_reserve_acct
-- ----------------------------
DROP TABLE IF EXISTS `agent_reserve_acct`;
CREATE TABLE `agent_reserve_acct`  (
  `id` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '备款账户id',
  `agent_id` bigint NOT NULL COMMENT '所属代理商',
  `name` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '备款账户名称',
  `reserve_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '备款账户金额',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '代理商备款账户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_reserve_acct_tran_detail
-- ----------------------------
DROP TABLE IF EXISTS `agent_reserve_acct_tran_detail`;
CREATE TABLE `agent_reserve_acct_tran_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '交易明细id',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '所属备款账户id',
  `tran_type` varchar(20) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '交易类型 TRAN_TYPE_INIT 初始化 TRAN_TYPE_MANUAL 手动',
  `tran_no` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '交易编号',
  `total_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '备款账户即时总金额',
  `tran_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `platform_id` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '平台',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_tran_no`(`tran_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 220 CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '代理商备款账户交易明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_reserve_acct_update_record
-- ----------------------------
DROP TABLE IF EXISTS `agent_reserve_acct_update_record`;
CREATE TABLE `agent_reserve_acct_update_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'id',
  `agent_id` bigint NOT NULL COMMENT '所属代理商',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属资金账户id',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '金额',
  `opt_type` tinyint NULL DEFAULT NULL COMMENT '资金操作类型 1加款 2减款',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '操作原因',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '代理商资金账户金额更新记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for agent_reserve_update_file
-- ----------------------------
DROP TABLE IF EXISTS `agent_reserve_update_file`;
CREATE TABLE `agent_reserve_update_file`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `update_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '更新记录id',
  `file_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件url',
  `deleted` int NULL DEFAULT NULL COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 785 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '代理商资金账户金额更新文件凭证' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for apply_advertiser
-- ----------------------------
DROP TABLE IF EXISTS `apply_advertiser`;
CREATE TABLE `apply_advertiser`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `apply_id` bigint NULL DEFAULT NULL COMMENT '开户申请id',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '开户申请广告账户关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for approval_match_fail_record
-- ----------------------------
DROP TABLE IF EXISTS `approval_match_fail_record`;
CREATE TABLE `approval_match_fail_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `approval_id` bigint NOT NULL COMMENT '打款审核id',
  `pay_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款账户名称',
  `pay_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款账户账号',
  `collect_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账户名称',
  `collect_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账号',
  `pay_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '打款金额 ',
  `received_time` datetime NULL DEFAULT NULL COMMENT '到账时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户对公打款审核失败记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for approval_template
-- ----------------------------
DROP TABLE IF EXISTS `approval_template`;
CREATE TABLE `approval_template`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `platform_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `approval_type_id` bigint NOT NULL COMMENT '审批类型code',
  `template_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '模版名称',
  `template_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '模版id',
  `form` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '空间信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 77 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '审批模版' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for approval_type
-- ----------------------------
DROP TABLE IF EXISTS `approval_type`;
CREATE TABLE `approval_type`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `approval_type_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批类型名',
  `form` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '控件信息',
  `platform_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 44 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '审批类型' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for bak_20261209_account
-- ----------------------------
DROP TABLE IF EXISTS `bak_20261209_account`;
CREATE TABLE `bak_20261209_account`  (
  `id` bigint NOT NULL DEFAULT 0 COMMENT '账户主键',
  `company_id` bigint NOT NULL COMMENT '公司主键（多租户隔离）',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户类型，22 类之一（v3.5 §2.2）',
  `owner` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属主体 customer/our/platform/partner/system（编码待确认 G-8）',
  `balance` bigint NOT NULL DEFAULT 0 COMMENT '余额（分）。我方推导余额，仅记账引擎可改',
  `frozen` bigint NOT NULL DEFAULT 0 COMMENT '冻结金额（分），正数。备款：frozen ≤ balance；已用授信：冻结中的额度，与 balance 无关',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '客户主键，客户侧才有值',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金池 public=对公 / private=对私（D-06）。仅客户侧四类账户有值',
  `agent_id` bigint NOT NULL DEFAULT 0 COMMENT '代理商主键，平台侧、合作方侧才有值；0 = 全局',
  `platform_account_id` bigint NULL DEFAULT NULL COMMENT '平台账户主键，指向 platform_account 行；平台侧账户必须有值（INV-13）',
  `bank_account_id` bigint NULL DEFAULT NULL COMMENT '银行账户主键，对公银行账户才有值',
  `scope_key` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '唯一键范围（工作流 §4）',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁，作 FOR UPDATE 的兜底校验（D-08）',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active' COMMENT 'active 正常 / disabled 已停用：余额与冻结都为 0 才能停用；停用后不参与记账、冻结与台账汇总，流水保留，可恢复',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for bak_20261209_journal
-- ----------------------------
DROP TABLE IF EXISTS `bak_20261209_journal`;
CREATE TABLE `bak_20261209_journal`  (
  `id` bigint NOT NULL DEFAULT 0 COMMENT '流水主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `account_id` bigint NOT NULL COMMENT '指向 account 行',
  `transaction_type` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类型，与模板一致',
  `transaction_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '业务交易标识（字符串，D-05）；来源表由 transaction_type 决定（D-13）',
  `entry_no` int NOT NULL COMMENT '分录腿序号，允许因可选腿缺席而跳号',
  `debit_amount` bigint NOT NULL DEFAULT 0 COMMENT '借方金额（分），正数',
  `credit_amount` bigint NOT NULL DEFAULT 0 COMMENT '贷方金额（分），正数',
  `balance_after` bigint NOT NULL COMMENT '记完这笔后的账户余额（分），供事后重算校验',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '冗余维度：客户主键',
  `ad_account_id` bigint NULL DEFAULT NULL COMMENT '冗余维度：广告账户主键',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '冗余维度：资金池，仅池可知的分录有值',
  `platform_fund_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '冗余维度：平台资金类型原始码',
  `template_version` int NOT NULL COMMENT '模板版本（总纲 1.3，一期即写入）',
  `accounting_date` date NULL DEFAULT NULL COMMENT '会计日期（总纲 1.3，一期即写入，二期启用）',
  `accounting_period` varchar(7) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '会计期间 YYYY-MM（总纲 1.3，一期即写入，二期启用）',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作人：人工操作记用户名，系统自动动作记 system；仅审计，迁移数据为空',
  `business_date` date NULL DEFAULT NULL COMMENT '业务发生日（v3.5 §7.1）：与 created_at（入账时间）分离，会计期间按它归期；历史行为空',
  `note` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注（v3.5 §7.1）：业务摘要 / 冲销原因；仅审计',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for bak_ocean_account_20261216
-- ----------------------------
DROP TABLE IF EXISTS `bak_ocean_account_20261216`;
CREATE TABLE `bak_ocean_account_20261216`  (
  `id` bigint NOT NULL DEFAULT 0 COMMENT '账户主键',
  `company_id` bigint NOT NULL COMMENT '公司主键（多租户隔离）',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户类型，22 类之一（v3.5 §2.2）',
  `owner` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属主体 customer/our/platform/partner/system（编码待确认 G-8）',
  `balance` bigint NOT NULL DEFAULT 0 COMMENT '余额（分）。我方推导余额，仅记账引擎可改',
  `frozen` bigint NOT NULL DEFAULT 0 COMMENT '冻结金额（分），正数。备款：frozen ≤ balance；已用授信：冻结中的额度，与 balance 无关',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '客户主键，客户侧才有值',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金池 public=对公 / private=对私（D-06）。仅客户侧四类账户有值',
  `agent_id` bigint NOT NULL DEFAULT 0 COMMENT '代理商主键，平台侧、合作方侧才有值；0 = 全局',
  `platform_account_id` bigint NULL DEFAULT NULL COMMENT '平台账户主键，指向 platform_account 行；平台侧账户必须有值（INV-13）',
  `bank_account_id` bigint NULL DEFAULT NULL COMMENT '银行账户主键，对公银行账户才有值',
  `scope_key` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '唯一键范围（工作流 §4）',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁，作 FOR UPDATE 的兜底校验（D-08）',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active' COMMENT 'active 正常 / disabled 已停用：余额与冻结都为 0 才能停用；停用后不参与记账、冻结与台账汇总，流水保留，可恢复',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for bak_ocean_platform_account_20261216
-- ----------------------------
DROP TABLE IF EXISTS `bak_ocean_platform_account_20261216`;
CREATE TABLE `bak_ocean_platform_account_20261216`  (
  `id` bigint NOT NULL DEFAULT 0 COMMENT '记录主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `agent_id` bigint NOT NULL COMMENT '我方代理商 ID，一个代理商挂多条业务线；0 = 全局',
  `platform_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台代码 oceanengine / tencent / xiaohongshu',
  `platform_scope` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '层级结构 account=账户分类结构 / wallet=钱包桶结构（编码待确认 G-8）',
  `platform_external_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台账户标识：账户结构 = 业务线 ID；钱包结构 = 大钱包 ID',
  `account_category` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户结构的业务线（本地推 / 千川 / AD…）；钱包行为空',
  `wallet_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '钱包的业务线 ad_only / ecp_only / local_only / ad_shared；账户行为空',
  `platform_fund_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台资金类型原始编码，不翻译；一行一个资金类型',
  `external_balance` bigint NOT NULL DEFAULT 0 COMMENT '平台接口返回的可用余额快照（分）',
  `fetched_at` datetime NULL DEFAULT NULL COMMENT '同步时间，判断余额是否过期',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for bak_orphan_excluded_20261210
-- ----------------------------
DROP TABLE IF EXISTS `bak_orphan_excluded_20261210`;
CREATE TABLE `bak_orphan_excluded_20261210`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '备款账户id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户名称',
  `reserve_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '备款金额',
  `used_advances_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '已垫款金额',
  `frozen_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '备款账户冻结金额',
  `business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款账户类型 BUSINESS_TO_BUSINESS 对公，BUSINESS_TO_BUSINESS对私',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `excluded_at` datetime NOT NULL,
  `exclude_reason` varchar(21) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT ''
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for contract_approval
-- ----------------------------
DROP TABLE IF EXISTS `contract_approval`;
CREATE TABLE `contract_approval`  (
  `id` bigint NOT NULL,
  `reuse_id` bigint NULL DEFAULT NULL,
  `corporate_id` int NOT NULL,
  `platform_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台名称',
  `cust_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '客户id',
  `contract_business` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '合同业务',
  `contract_form` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '纸质合同' COMMENT '合同形式',
  `company_principal` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '公司主体',
  `cust_principal` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '客户主体',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批code',
  `approval_status_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `contract_status` int NOT NULL DEFAULT 1 COMMENT '合同状态',
  `start_time` date NOT NULL COMMENT '合同开始时间',
  `end_time` date NOT NULL COMMENT '合同结束时间',
  `length_of_time` int NULL DEFAULT NULL COMMENT '合同时长',
  `advance_status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '垫款状态',
  `file_num` int NULL DEFAULT NULL COMMENT '文件数量',
  `file_name` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `original_files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '原始文件列表',
  `updated_files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '修订文件列表',
  `archived_files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '归档文件列表',
  `applicant_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '申请人',
  `applicant_time` datetime NOT NULL COMMENT '申请时间',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '合同审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for contract_association_approval
-- ----------------------------
DROP TABLE IF EXISTS `contract_association_approval`;
CREATE TABLE `contract_association_approval`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NOT NULL,
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `contract_type` int NOT NULL COMMENT '合同类型',
  `approval_status_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `advertiser_entity_name` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主主体名称',
  `associated_entity` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '关联主体或报备主体',
  `company_principal` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '公司主体名称',
  `related_screenshot` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '相关截图',
  `contract_id` bigint NULL DEFAULT NULL COMMENT '关联合同Id',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `remark` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '备注',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '合同报备/关联审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for corporate
-- ----------------------------
DROP TABLE IF EXISTS `corporate`;
CREATE TABLE `corporate`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '公司名称',
  `system_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '系统名称',
  `corporate_abbreviation` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '公司简称',
  `deleted` int NOT NULL DEFAULT 1,
  `version` int NOT NULL DEFAULT 0,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 100003 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '公司表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for corporate_config
-- ----------------------------
DROP TABLE IF EXISTS `corporate_config`;
CREATE TABLE `corporate_config`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_config_type_id` bigint NOT NULL COMMENT '公司配置类型',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '关联公司Id',
  `config` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '配置信息',
  `deleted` int NOT NULL DEFAULT 1,
  `version` int NOT NULL DEFAULT 0,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT (now()),
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '公司配置信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for corporate_config_type
-- ----------------------------
DROP TABLE IF EXISTS `corporate_config_type`;
CREATE TABLE `corporate_config_type`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_config_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '配置名称',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '状态 1.正常 0.删除',
  `version` int NOT NULL DEFAULT 0,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT (now()),
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '公司配置类型' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for cust_follow_up_record
-- ----------------------------
DROP TABLE IF EXISTS `cust_follow_up_record`;
CREATE TABLE `cust_follow_up_record`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `subject_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户主体',
  `attribute` tinyint(1) NULL DEFAULT NULL COMMENT '客户属性',
  `respon_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '负责人',
  `product` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户产品',
  `liaison` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '联系人',
  `liaison_mobile` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '联系方式',
  `position` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户职位',
  `industry` int NULL DEFAULT NULL COMMENT '客户行业',
  `demand` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户需求',
  `budget` decimal(10, 2) NULL DEFAULT NULL COMMENT '客户预算',
  `follow_status` tinyint(1) NULL DEFAULT NULL COMMENT '跟进阶段',
  `is_public` tinyint(1) NULL DEFAULT 1 COMMENT '系统标签',
  `remarks` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '是否公海池（0：是  1：否）',
  `corporate_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户跟进记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for cust_follow_up_record_circulation
-- ----------------------------
DROP TABLE IF EXISTS `cust_follow_up_record_circulation`;
CREATE TABLE `cust_follow_up_record_circulation`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `follow_up_id` bigint NULL DEFAULT NULL COMMENT '跟进记录ID',
  `remark` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '文件',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作人',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `follow_up_id_index`(`follow_up_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户跟进——流转记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for cust_follow_up_record_platform
-- ----------------------------
DROP TABLE IF EXISTS `cust_follow_up_record_platform`;
CREATE TABLE `cust_follow_up_record_platform`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `follow_up_id` bigint NULL DEFAULT NULL COMMENT '跟进记录ID',
  `platform_id` int NULL DEFAULT NULL COMMENT '平台ID（字典：CUST_FOLLOW_UP_PLATFORM）',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户跟进记录——平台' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for cust_follow_up_record_times
-- ----------------------------
DROP TABLE IF EXISTS `cust_follow_up_record_times`;
CREATE TABLE `cust_follow_up_record_times`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `follow_up_id` bigint NULL DEFAULT NULL COMMENT '跟进记录ID',
  `open_time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '首次开户日期',
  `pay_time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '首次充值日期',
  `cost_time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '抽次消耗日期',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `follow_up_id_index`(`follow_up_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户跟进——时间记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for cust_pay_record_screenshot
-- ----------------------------
DROP TABLE IF EXISTS `cust_pay_record_screenshot`;
CREATE TABLE `cust_pay_record_screenshot`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款记录id',
  `screenshot_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '截图地址',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户打款记录截图' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_agent
-- ----------------------------
DROP TABLE IF EXISTS `customer_agent`;
CREATE TABLE `customer_agent`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `cust_id` bigint NULL DEFAULT NULL,
  `agent_id` bigint NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户—代理商关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_bill
-- ----------------------------
DROP TABLE IF EXISTS `customer_bill`;
CREATE TABLE `customer_bill`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'id',
  `tran_content` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易内容',
  `tran_out_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '转出账户id',
  `tran_out_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '转出账户名称',
  `tran_in_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '转入账户id',
  `tran_in_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '转入账户名称',
  `tran_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `truth_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '实付金额',
  `tran_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易编号',
  `tran_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户名称',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易code',
  `platform_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `pay_record_bill_key` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci GENERATED ALWAYS AS (if((`tran_code` = _utf8mb4'CUSTPAY'),concat(`cust_id`,_utf8mb4':',`tran_id`),NULL)) VIRTUAL COMMENT '打款认领账单业务幂等键，由客户 ID 和交易 ID 生成；其他账单类型为空' NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_pay_record_bill`(`pay_record_bill_key` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户对账单' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_group_info
-- ----------------------------
DROP TABLE IF EXISTS `customer_group_info`;
CREATE TABLE `customer_group_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '客户id',
  `message_platform_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '消息平台id',
  `group_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群名称',
  `group_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群id',
  `client_id` int NULL DEFAULT NULL,
  `wechat_user_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '绑定群企微用户id',
  `guid` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '实例id',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 112 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户群信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_info
-- ----------------------------
DROP TABLE IF EXISTS `customer_info`;
CREATE TABLE `customer_info`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `tags` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `cust_marker` varchar(5) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '客户标识',
  `cust_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户名称',
  `cust_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `liaison` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '客户联系人',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户联系电话',
  `payment_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款类型',
  `business_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '客户商务',
  `respons_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户负责人',
  `medium_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户媒介',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `recipient_ids` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账户Ids',
  `follow_up_id` bigint NULL DEFAULT NULL COMMENT '商机ID',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT 'varchar',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_invoice_informatio
-- ----------------------------
DROP TABLE IF EXISTS `customer_invoice_informatio`;
CREATE TABLE `customer_invoice_informatio`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `invoice_title_type` int NOT NULL COMMENT '开票抬头类型 1.企业, 2个人',
  `invoice_title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票抬头',
  `invoice_title_id` bigint NULL DEFAULT NULL COMMENT '开票抬头ID（客户打款账户ID）',
  `tin` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '纳税人识别号',
  `bank_num` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '银行卡号',
  `opening_bank` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `email` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票邮箱',
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票电话',
  `address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '开票地址',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 636 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户开票信息' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_pay_acct
-- ----------------------------
DROP TABLE IF EXISTS `customer_pay_acct`;
CREATE TABLE `customer_pay_acct`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '打款账户id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属备款账户',
  `business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款账户类型 BUSINESS_TO_BUSINESS 对公，BUSINESS_TO_BUSINESS对私',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款账户名称',
  `bank_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '银行卡卡号',
  `bank_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户行',
  `bank_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户行行号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1934418624508211233 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户打款账户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_pay_acct_history_record
-- ----------------------------
DROP TABLE IF EXISTS `customer_pay_acct_history_record`;
CREATE TABLE `customer_pay_acct_history_record`  (
  `id` bigint NOT NULL,
  `customer_pay_acct_id` bigint NOT NULL,
  `history_bank_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '历史银行卡名称',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户打款账户名称历史记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_pay_invoice_relation
-- ----------------------------
DROP TABLE IF EXISTS `customer_pay_invoice_relation`;
CREATE TABLE `customer_pay_invoice_relation`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '打款记录ID',
  `invoice_id` bigint NULL DEFAULT NULL COMMENT '开票记录ID',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '拆分明细金额',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '打款—开票记录关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_pay_record
-- ----------------------------
DROP TABLE IF EXISTS `customer_pay_record`;
CREATE TABLE `customer_pay_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户id',
  `pay_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款账户名称',
  `pay_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款账户账号',
  `collect_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账户名称',
  `collect_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账号',
  `pay_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '打款金额',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属备款账户id',
  `received_time` datetime NULL DEFAULT NULL COMMENT '到账时间',
  `serial_num` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '流水号',
  `approval_status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审核状态 1 待审核，2已审核 ',
  `claim_status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '认领状态 1 已认领，2 未认领 ',
  `record_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '类型 1 手动补录，2 邮件推送 ',
  `claim_time` datetime NULL DEFAULT NULL COMMENT '认领时间 ',
  `claim_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '认领人',
  `pay_screenshot` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款截图 ',
  `collect_bank_balance` decimal(14, 2) NULL DEFAULT NULL COMMENT '收款账户余额',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户对公打款记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_pay_record_secondary
-- ----------------------------
DROP TABLE IF EXISTS `customer_pay_record_secondary`;
CREATE TABLE `customer_pay_record_secondary`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `pay_attribute` tinyint(1) NULL DEFAULT NULL COMMENT '业务属性 打款→ 1.客户打款端口 / 2.我司打款端口，退款→ 1.端口退款客户 / 2.端口退款我司',
  `business_type` tinyint NULL DEFAULT NULL COMMENT '业务类型 (1 打款 / 2 退款)',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `recipient_id` bigint NULL DEFAULT NULL COMMENT '二代收款账户ID',
  `pay_acct_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `pay_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `pay_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '金额',
  `reserve_fund_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户ID',
  `received_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `approval_status` tinyint(1) NULL DEFAULT NULL COMMENT '审批状态 1 审批中 2 已拒绝 3 已同意',
  `pay_screenshot` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '打款截图',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批编号',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批状态',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `receipt_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收款账户',
  `bank_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收款账号',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '二代_对公打款记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_pay_record_update_log
-- ----------------------------
DROP TABLE IF EXISTS `customer_pay_record_update_log`;
CREATE TABLE `customer_pay_record_update_log`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'id',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款记录id',
  `opt_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '1.更换客户 2，取消认领',
  `opt_person` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '操作人',
  `before_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '操作前数据',
  `after_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '操作后数据',
  `opt_time` datetime NULL DEFAULT NULL COMMENT '操作时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户对公打款记录编辑日志记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_pay_red_invoice_relation
-- ----------------------------
DROP TABLE IF EXISTS `customer_pay_red_invoice_relation`;
CREATE TABLE `customer_pay_red_invoice_relation`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '打款记录ID',
  `red_invoice_id` bigint NULL DEFAULT NULL COMMENT '红票记录ID',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '拆分明细金额',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '打款—红票记录关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_pay_refund_relation
-- ----------------------------
DROP TABLE IF EXISTS `customer_pay_refund_relation`;
CREATE TABLE `customer_pay_refund_relation`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '打款记录ID',
  `refund_record_id` bigint NULL DEFAULT NULL COMMENT '退款记录ID',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '拆分明细金额',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '打款—退款记录关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_private_pay_record
-- ----------------------------
DROP TABLE IF EXISTS `customer_private_pay_record`;
CREATE TABLE `customer_private_pay_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户id',
  `pay_acct_id` bigint NULL DEFAULT NULL COMMENT '打款账户id',
  `pay_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款账户名称',
  `pay_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款账户账号',
  `receipt_id` bigint NULL DEFAULT NULL COMMENT '收款账户id',
  `collect_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账户名称',
  `collect_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账号',
  `pay_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '打款金额',
  `extra_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '补充金额',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '补充原因',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属备款账户id',
  `received_time` datetime NULL DEFAULT NULL COMMENT '到账时间',
  `claim_time` datetime NULL DEFAULT NULL COMMENT '认领时间 ',
  `claim_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '认领人',
  `approval_status` tinyint(1) NULL DEFAULT 1 COMMENT '审核状态 1 待审核，2已审核 ',
  `pay_screenshot` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '打款截图 ',
  `supplement_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '补充金额',
  `supplement_reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '补充原因',
  `reject_reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '驳回原因',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户对私打款记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_refund_cash_approval
-- ----------------------------
DROP TABLE IF EXISTS `customer_refund_cash_approval`;
CREATE TABLE `customer_refund_cash_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '申请人',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `reserve_acct_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '备款账户id',
  `pay_account_id` bigint NULL DEFAULT NULL COMMENT '公司打款账号ID',
  `pay_bank_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '公司打款账号',
  `pay_bank_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '公司打款银行名称',
  `pay_opening_bank` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '公司打款开户行',
  `pay_opening_bank_num` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '公司打款开户行号',
  `pay_business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款类型',
  `recipient_account_id` bigint NULL DEFAULT NULL COMMENT '收款账户ID',
  `recipient_bank_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款银行卡号',
  `recipient_bank_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款银行名称',
  `recipient_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `recipient_business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '收款类型',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '退款金额',
  `reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '退款原因',
  `files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批code',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `red_invoice_amount` decimal(10, 2) NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2134952333311012865 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户退现金申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_reserve_acct
-- ----------------------------
DROP TABLE IF EXISTS `customer_reserve_acct`;
CREATE TABLE `customer_reserve_acct`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '备款账户id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户名称',
  `reserve_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '备款金额',
  `used_advances_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '已垫款金额',
  `frozen_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '备款账户冻结金额',
  `business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款账户类型 BUSINESS_TO_BUSINESS 对公，BUSINESS_TO_BUSINESS对私',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户备款账户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_reserve_acct_tran_detail
-- ----------------------------
DROP TABLE IF EXISTS `customer_reserve_acct_tran_detail`;
CREATE TABLE `customer_reserve_acct_tran_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '交易明细id',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属备款账户id',
  `tran_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易类型 TRAN_TYPE_INIT 初始化 TRAN_TYPE_MANUAL 手动',
  `tran_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `total_amount` decimal(14, 2) NOT NULL COMMENT '备款账户即时总金额',
  `reserve_balance` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '备款余额',
  `advances_used_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '垫款已用金额',
  `reserve_modified_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '备款变更金额',
  `advances_modified_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '垫款变更金额',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '明细描述',
  `tran_no` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1949658567049142281 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户备款账户交易明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_reserve_acct_update_record
-- ----------------------------
DROP TABLE IF EXISTS `customer_reserve_acct_update_record`;
CREATE TABLE `customer_reserve_acct_update_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属资金账户id',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '金额',
  `opt_type` tinyint NULL DEFAULT NULL COMMENT '资金操作类型 1加款 2减款',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '操作原因',
  `advertiser_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `approval_status` tinyint(1) NULL DEFAULT 1 COMMENT '审批状态 1 审批中 2 已拒绝 3 已同意',
  `approval_person` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批人',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `refuse_reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '拒绝原因',
  `rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '实际金额',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '资金账户金额更新记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for customer_reserve_update_file
-- ----------------------------
DROP TABLE IF EXISTS `customer_reserve_update_file`;
CREATE TABLE `customer_reserve_update_file`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `update_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '更新记录id',
  `file_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件url',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 12 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '资金账户金额更新文件凭证' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for distribution_mode
-- ----------------------------
DROP TABLE IF EXISTS `distribution_mode`;
CREATE TABLE `distribution_mode`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `acct_type_id` bigint NOT NULL COMMENT '账户分类id',
  `distribution_mode_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '投放形式名称',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 12 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '投放形式' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for export_task_record
-- ----------------------------
DROP TABLE IF EXISTS `export_task_record`;
CREATE TABLE `export_task_record`  (
  `id` bigint NOT NULL,
  `export_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '导出类型',
  `file_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '导出文件地址',
  `export_status` tinyint(1) NULL DEFAULT NULL COMMENT '导出状态（1：导出中 2：导出成功 3：导出失败）',
  `time_consum` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '耗时',
  `total` int NULL DEFAULT NULL COMMENT '导出记录数',
  `source_type` tinyint(1) NULL DEFAULT NULL COMMENT '来源类型（1：巨量 2：小红书）',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '导出任务记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for fail_rule_info
-- ----------------------------
DROP TABLE IF EXISTS `fail_rule_info`;
CREATE TABLE `fail_rule_info`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `rule_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '规则名称',
  `subject_names` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '主体名称列表',
  `trigger_amount` decimal(10, 2) NULL DEFAULT NULL COMMENT '触发金额（单位w）',
  `reminder_time_type` tinyint(1) NULL DEFAULT NULL COMMENT '提醒时间类型（1：每月  2：第2月）',
  `reminder_days` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '提醒日期列表',
  `reminder_time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '提醒时间',
  `reminder_user_type` tinyint(1) NULL DEFAULT NULL COMMENT '提醒人员类型（1：客户负责人  2：指定指定人员）',
  `reminder_users` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '指定提醒人员列表',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for feishu_message_card_info
-- ----------------------------
DROP TABLE IF EXISTS `feishu_message_card_info`;
CREATE TABLE `feishu_message_card_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `feishu_message_card_type_id` bigint NOT NULL COMMENT '飞书消息卡片类型id',
  `template_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '飞书消息模版id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 11 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '飞速消息卡片信息' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for feishu_message_card_type
-- ----------------------------
DROP TABLE IF EXISTS `feishu_message_card_type`;
CREATE TABLE `feishu_message_card_type`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `type_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '类型名称',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '飞书消息卡片类型' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for frozen_record
-- ----------------------------
DROP TABLE IF EXISTS `frozen_record`;
CREATE TABLE `frozen_record`  (
  `frozen_id` bigint NOT NULL AUTO_INCREMENT COMMENT '冻结主键',
  `account_id` bigint NOT NULL COMMENT '指向 account 行。备款冻结挂 customer_prepaid 行，授信冻结挂 customer_credit_used 行',
  `transaction_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '发起这笔冻结的业务交易标识；手动冻结为空',
  `freeze_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'business 业务冻结（事务内自动释放）/ manual 人工冻结（人工发起人工解冻）',
  `amount` bigint NOT NULL COMMENT '冻结金额（分），正数',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'frozen / released / pending_release',
  `reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '人工冻结原因或释放失败原因；原因不枚举',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '冻结登记时间',
  `released_at` datetime NULL DEFAULT NULL COMMENT '解冻时间，可空',
  PRIMARY KEY (`frozen_id`) USING BTREE,
  INDEX `idx_frozen_account_status`(`account_id` ASC, `status` ASC) USING BTREE,
  INDEX `idx_frozen_tx`(`transaction_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 60 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '冻结记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for frozen_records
-- ----------------------------
DROP TABLE IF EXISTS `frozen_records`;
CREATE TABLE `frozen_records`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '冻结记录id',
  `corporate_id` bigint NOT NULL COMMENT '公司ID',
  `account_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '所属资金账户id，对应 account.id',
  `frozen_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '冻结单号，幂等键，由调用方传入',
  `related_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '关联业务单号，由调用方传入',
  `frozen_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '冻结类型：recharge 充值，withdraw 提现，manual 人工，risk_control 风控',
  `transaction_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '冻结凭证号',
  `amount` bigint NOT NULL COMMENT '冻结金额，单位分；原始冻结额，此后不变',
  `remaining_amount` bigint NOT NULL DEFAULT 0 COMMENT '剩余冻结额，单位分；部分释放或扣划后递减，为0时才转终态。新建时等于amount',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'frozen' COMMENT '状态：frozen 冻结中（含部分处理后仍有剩余），released 已释放，deducted 已扣划；剩余额为0时按最后一笔动作定终态',
  `reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '冻结原因',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作人，由调用方传入',
  `release_transaction_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '最后一次释放或扣划凭证号，兼作部分处理的幂等判据；只存最后一次，故同一冻结单的多笔部分处理必须串行',
  `release_time` datetime NULL DEFAULT NULL COMMENT '最后一次释放或扣划时间',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_frozen_no`(`corporate_id` ASC, `frozen_no` ASC) USING BTREE,
  INDEX `idx_transaction_account`(`transaction_no` ASC, `account_id` ASC) USING BTREE,
  INDEX `idx_fund_status`(`account_id` ASC, `status` ASC) USING BTREE,
  INDEX `idx_corp_status`(`corporate_id` ASC, `status` ASC) USING BTREE,
  INDEX `idx_corp_type_status`(`corporate_id` ASC, `frozen_type` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '资金冻结记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for hot_material_advertiser
-- ----------------------------
DROP TABLE IF EXISTS `hot_material_advertiser`;
CREATE TABLE `hot_material_advertiser`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `advertiser_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `acct_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户类型 ad,qianchuan,benditui',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商id',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 109852 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '爆款裂变广告账户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for hot_material_advertiser_cost
-- ----------------------------
DROP TABLE IF EXISTS `hot_material_advertiser_cost`;
CREATE TABLE `hot_material_advertiser_cost`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `advertiser_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `material_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材id',
  `material_name` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材名称',
  `stat_cost` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '累计消耗',
  `click_cnt` bigint NULL DEFAULT NULL COMMENT '累计点击次数',
  `attribution_convert_cnt` bigint NULL DEFAULT NULL COMMENT '转化数',
  `attribution_conversion_rate` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '转化率',
  `ctr` decimal(14, 2) NULL DEFAULT NULL COMMENT '点击率',
  `start_time` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '结束时间',
  `video_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频id',
  `video_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '视频url',
  `poster_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '首针截图url',
  `file_name` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件名称',
  `format` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频格式',
  `size` decimal(10, 5) NULL DEFAULT NULL COMMENT '视频大小',
  `duration` decimal(10, 5) NULL DEFAULT NULL COMMENT '视频时长',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 340795 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '广告账户视频素材消耗数据' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for hot_material_advertiser_cost_100000
-- ----------------------------
DROP TABLE IF EXISTS `hot_material_advertiser_cost_100000`;
CREATE TABLE `hot_material_advertiser_cost_100000`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `advertiser_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `material_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材id',
  `material_name` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材名称',
  `stat_cost` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '累计消耗',
  `click_cnt` bigint NULL DEFAULT NULL COMMENT '累计点击次数',
  `attribution_convert_cnt` bigint NULL DEFAULT NULL COMMENT '转化数',
  `attribution_conversion_rate` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '转化率',
  `ctr` decimal(14, 2) NULL DEFAULT NULL COMMENT '点击率',
  `start_time` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '结束时间',
  `video_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频id',
  `video_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '视频url',
  `poster_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '首针截图url',
  `file_name` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件名称',
  `format` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频格式',
  `size` decimal(10, 5) NULL DEFAULT NULL COMMENT '视频大小',
  `duration` decimal(10, 5) NULL DEFAULT NULL COMMENT '视频时长',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 340795 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '广告账户视频素材消耗数据' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for hot_material_advertiser_material
-- ----------------------------
DROP TABLE IF EXISTS `hot_material_advertiser_material`;
CREATE TABLE `hot_material_advertiser_material`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `advertiser_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `material_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 45 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '广告账户素材表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for hot_material_derive_task
-- ----------------------------
DROP TABLE IF EXISTS `hot_material_derive_task`;
CREATE TABLE `hot_material_derive_task`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `material_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材id',
  `advertiser_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `material_file_name` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材文件名称',
  `strategies` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '生效策略',
  `exclude_strategies` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '禁止策略',
  `submit_status_code` bigint NULL DEFAULT NULL COMMENT '提交任务返回码',
  `submit_status_message` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '提交任务返回信息',
  `task_id` bigint NULL DEFAULT NULL COMMENT '裂变任务id',
  `task_status` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '0.00' COMMENT '任务状态  FAILED 任务失败 INIT 任务初始化 PART_SUCCESS 任务部分成功 PPOCESSING 任务处理中 SUCCESS 任务成功',
  `status_code` bigint NULL DEFAULT NULL COMMENT '任务状态错误码',
  `status_message` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '任务状态错误信息',
  `origin_material_id` bigint NULL DEFAULT NULL COMMENT '原爆款素材 ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 104 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '爆款裂变任务' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for hot_material_derive_task_video
-- ----------------------------
DROP TABLE IF EXISTS `hot_material_derive_task_video`;
CREATE TABLE `hot_material_derive_task_video`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `hot_material_derive_id` bigint NOT NULL COMMENT '爆款裂变任务id',
  `video_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频 ID',
  `video_url` varchar(5000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '预览链接',
  `poster_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频首帧截图',
  `video_size` bigint NULL DEFAULT NULL COMMENT '视频大小',
  `duration` decimal(10, 5) NOT NULL COMMENT '视频时长',
  `title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频标题',
  `strategy` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '策略 CLIP_REPLACE ,DERIVE_FROM_CHOSEN_HOT_MID,DERIVE_FROM_INDUSTRY_HOT_PATTERN,HOT_PRE_VIDEO,MIX_CUT,PRE_VIDEO_CLIP_REPLACE,ROBOT_REPLACE ',
  `strategy_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '生效策略名称',
  `strategy_description` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '生效策略说明',
  `apply_times` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '策略生效的视频时间戳',
  `upload_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '上传到素材库结果',
  `upload_status_message` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '上传到素材',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '爆款裂变任务视频' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for hot_material_upload_video_cost
-- ----------------------------
DROP TABLE IF EXISTS `hot_material_upload_video_cost`;
CREATE TABLE `hot_material_upload_video_cost`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `advertiser_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `acct_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户类型 ad,qianchuan,benditui',
  `material_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材id',
  `material_name` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '素材名称',
  `video_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频id',
  `video_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '视频url',
  `poster_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '首针截图url',
  `file_name` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件名称',
  `video_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '视频类型 1，裂变视频 ，2 二创视频',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户类型id',
  `stat_cost` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '累计消耗',
  `roi` decimal(14, 2) NULL DEFAULT 0.00 COMMENT 'roi',
  `cost` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '成本',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商id',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '上传素材消耗数据表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for industry_class_info
-- ----------------------------
DROP TABLE IF EXISTS `industry_class_info`;
CREATE TABLE `industry_class_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `industry_class_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业分类名称',
  `acct_type_rule_id` int NOT NULL COMMENT '账户分类规则id',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2030821836538204165 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '行业分类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for industry_class_rule_info
-- ----------------------------
DROP TABLE IF EXISTS `industry_class_rule_info`;
CREATE TABLE `industry_class_rule_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `first_industry_id` int NULL DEFAULT NULL COMMENT '一级行业id',
  `second_industry_id` bigint NULL DEFAULT NULL,
  `distribution_mode_id` bigint NULL DEFAULT NULL COMMENT '投放形式',
  `industry_class_id` bigint NOT NULL COMMENT '行业分类id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10139 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '行业分类规则' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for invoice_approval
-- ----------------------------
DROP TABLE IF EXISTS `invoice_approval`;
CREATE TABLE `invoice_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票客户',
  `invoice_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票主体',
  `invoice_type` int NOT NULL COMMENT '开票类型',
  `invoice_detail` int NULL DEFAULT NULL COMMENT '开票明细',
  `invoice_title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票抬头',
  `invoice_title_id` bigint NOT NULL DEFAULT 0 COMMENT '开票抬头id',
  `invoice_title_type` int NOT NULL COMMENT '开票抬头类型',
  `tin` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '纳税人识别号',
  `bank_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户账号或银行卡号',
  `opening_bank` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `blue_invoice_number` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '蓝票编号',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票邮箱',
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票电话',
  `address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '开票地址',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '开票金额',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批编号',
  `apply_type` int NOT NULL DEFAULT 1 COMMENT '申请类型 1先付后开，2先开后付',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态code',
  `reamark` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  `payer` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款人',
  `invoice_payment_type` int NULL DEFAULT NULL COMMENT '打款类型',
  `contract_id` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '关联合同id',
  `contract_remarks` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `blue_invoice_method` int NOT NULL DEFAULT 2 COMMENT '开票申请方式 1.私对公，2.公对公',
  `is_relation` int NOT NULL DEFAULT 0 COMMENT '1、未关联，2、已关联 0 先付后开无需关联',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2013447667966222339 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '开票申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for invoice_approval_invoice_file
-- ----------------------------
DROP TABLE IF EXISTS `invoice_approval_invoice_file`;
CREATE TABLE `invoice_approval_invoice_file`  (
  `id` bigint NOT NULL,
  `invoice_id` bigint NOT NULL,
  `file_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发票下载链接',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '开票审批管理发票文件' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for invoice_approval_legal_entity_certificate
-- ----------------------------
DROP TABLE IF EXISTS `invoice_approval_legal_entity_certificate`;
CREATE TABLE `invoice_approval_legal_entity_certificate`  (
  `id` bigint NOT NULL,
  `invoice_approval_id` bigint NOT NULL,
  `certificate_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '开票法人凭证' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for invoice_approval_screenshot
-- ----------------------------
DROP TABLE IF EXISTS `invoice_approval_screenshot`;
CREATE TABLE `invoice_approval_screenshot`  (
  `id` bigint NOT NULL COMMENT 'id',
  `invoice_approval_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票申请记录id',
  `screenshot_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '截图地址',
  `feishu_file_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '飞书文件标识码',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '开票申请记录截图' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for invoice_cost
-- ----------------------------
DROP TABLE IF EXISTS `invoice_cost`;
CREATE TABLE `invoice_cost`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `remark` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '描述',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 20 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '开票费用性质' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for invoice_record
-- ----------------------------
DROP TABLE IF EXISTS `invoice_record`;
CREATE TABLE `invoice_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票客户',
  `invoice_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票主体',
  `invoice_type` int NOT NULL COMMENT '开票类型',
  `invoice_detail` int NULL DEFAULT NULL COMMENT '开票明细',
  `invoice_title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票抬头',
  `invoice_title_type` int NOT NULL COMMENT '开票抬头类型',
  `tin` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '纳税人识别号',
  `bank_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户账号或银行卡号',
  `opening_bank` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票邮箱',
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票电话',
  `address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '开票地址',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '开票金额',
  `approval_id` bigint NULL DEFAULT NULL COMMENT '审批编号',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '开票记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for invoice_red
-- ----------------------------
DROP TABLE IF EXISTS `invoice_red`;
CREATE TABLE `invoice_red`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '发票类型',
  `invoice_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '发票号码',
  `buyer_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '购买方名称',
  `seller_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '销售方名称',
  `items` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '明细列表',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '发票金额（负数）',
  `issue_date` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开票日期',
  `files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '发票文件url',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整数据json',
  `relation_id` bigint NULL DEFAULT NULL COMMENT '关联id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '红字发票表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for kuaishou_acct_apply
-- ----------------------------
DROP TABLE IF EXISTS `kuaishou_acct_apply`;
CREATE TABLE `kuaishou_acct_apply`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `approval_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批id',
  `approval_status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批状态 1.',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `respons_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户负责人',
  `respons_dept_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户负责人部门',
  `medium_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户媒介',
  `agent_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '代理商',
  `platform_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '营销平台',
  `acct_type_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类',
  `ks_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '快手id',
  `ks_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '快手绑定手机号',
  `shop_url` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '小店链接',
  `good_url` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '商品链接',
  `business_license` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '营业执照',
  `trademark_register` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '商标注册证',
  `trademark_auth_book` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '商标授权书',
  `public_auth_info` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '对公认证信息',
  `cert_no` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '身份证号',
  `cert_positive` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '省份证正面',
  `cert_opposite` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '省份证反面',
  `legal_person_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '法人名称',
  `bank_info` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '银行及支行信息',
  `bank_no` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '银行账号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '快手开户申请表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_ad_account_sync
-- ----------------------------
DROP TABLE IF EXISTS `ledger_ad_account_sync`;
CREATE TABLE `ledger_ad_account_sync`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '广告账户同步记录主键',
  `company_id` bigint NOT NULL COMMENT '系统公司 ID，对应 corporate.id',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台代码，OCEAN 巨量 / TENCENT 腾讯广告 / XHS 小红书',
  `ad_account_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '平台投放账户 ID；小红书使用子账户 ID',
  `ad_account_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '本地账户主数据中的广告账户名称',
  `business_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '' COMMENT '巨量业务类型，AD 广告 / QIANCHUAN 千川 / LOCAL 本地推 / STAR 星图；空字符串表示未识别或不适用',
  `business_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '巨量账户分类原始名称',
  `campaign_account_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '小红书投放账户 ID',
  `agent_id` bigint NOT NULL COMMENT '系统内部代理商 ID，对应 agent_info.id',
  `customer_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '系统客户 ID；归属待核对时可能为空',
  `account_status` int NULL DEFAULT NULL COMMENT '源账户状态值，按对应平台主数据解释',
  `fund_scope_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金归集范围类型，例如 AD_ACCOUNT 广告账户',
  `fund_scope_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '对应资金归集范围的账户 ID',
  `source_record_id` bigint NOT NULL COMMENT '平台本地主数据记录 ID；仅来自巨量平台列表时使用账户分类配置 ID',
  `ocean_manager_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '巨量代理账户 ID，对应账户分类配置的 acct_id',
  `wallet_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '共享钱包类型：MAIN_WALLET 大钱包 / SUB_CONSUME_WALLET 投放子钱包 / SUB_MANAGE_WALLET 备款钱包',
  `main_wallet_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属大钱包 ID，大钱包自身为空',
  `sync_status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '同步状态，CONFIRMED 已确认 / REVIEW 待核对 / SOURCE_INACTIVE 来源失效',
  `last_seen_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近一次新增或更新时确认账户存在的时间',
  `last_synced_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '最近一次同步写入或标记来源失效的时间',
  `carry_enabled` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否允许账户自动前返结转，0 禁用 / 1 启用',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_ledger_ad_account`(`company_id` ASC, `platform` ASC, `ad_account_id` ASC, `business_type` ASC) USING BTREE,
  INDEX `idx_ledger_wallet`(`company_id` ASC, `platform` ASC, `business_type` ASC, `wallet_type` ASC, `ad_account_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 34203 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '广告账户同步' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_cutover_state
-- ----------------------------
DROP TABLE IF EXISTS `ledger_cutover_state`;
CREATE TABLE `ledger_cutover_state`  (
  `company_id` bigint NOT NULL COMMENT '公司标识',
  `mode` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '已确认生效的模式：GRAY / PARALLEL / ENGINE_ONLY',
  `confirmed_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'system' COMMENT '确认来源：startup / refresh / manual',
  `confirmed_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '确认时间',
  PRIMARY KEY (`company_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '记账引擎切换模式确认记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_front_rebate_carry
-- ----------------------------
DROP TABLE IF EXISTS `ledger_front_rebate_carry`;
CREATE TABLE `ledger_front_rebate_carry`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `carry_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结转单号，同时作为引擎 front_rebate_cost 的业务交易标识',
  `ad_account_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '广告账户标识',
  `ad_account_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台',
  `fund_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CASH' COMMENT '平台资金类型',
  `scope_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'AD_ACCOUNT' COMMENT '分池范围类型',
  `scope_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '分池范围标识；为空时等同 ad_account_id',
  `cash_cent` bigint NOT NULL COMMENT '消耗·现金（分）',
  `reward_cent` bigint NOT NULL COMMENT '消耗·赠款（分）',
  `consume_cent` bigint NOT NULL COMMENT '消耗·总（分）= 现金 + 赠款',
  `platform_cost_cent` bigint NOT NULL DEFAULT 0 COMMENT '平台该资金类型当日消耗（分）',
  `unknown_funded_cent` bigint NOT NULL DEFAULT 0 COMMENT '当日由待核对资金承担的消耗（分）',
  `matched_cent` bigint NOT NULL COMMENT '本次按 FIFO 匹配到的充值金额（分）',
  `carry_cent` bigint NOT NULL COMMENT '结转前返（分）',
  `business_date` date NOT NULL COMMENT '消耗业务日期',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '登记人',
  `source` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'MANUAL' COMMENT '来源：MANUAL / OCEAN_MANUAL / OCEAN_AUTO',
  `replay_key` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '重跑幂等键：平台|范围类型|范围标识|资金类型|业务日',
  `version` int NOT NULL DEFAULT 1 COMMENT '更正版本号；同一 replay_key 递增',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'POSTED' COMMENT 'POSTED / REVERSED',
  `reversed_carry_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '被本单冲销的原结转单号',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注：试算依据、确认口径等',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登记时间',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '本次匹配批次的代理商 ID',
  `customer_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '本次匹配批次的客户 ID',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户备款资金池 public/private/mixed',
  `agent_mixed` tinyint(1) NOT NULL DEFAULT 0 COMMENT '匹配多个代理商或部分归属未知',
  `customer_mixed` tinyint(1) NOT NULL DEFAULT 0 COMMENT '匹配多个客户或部分归属未知',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_front_rebate_carry_no`(`company_id` ASC, `carry_no` ASC) USING BTREE,
  UNIQUE INDEX `uk_front_rebate_carry_replay`(`company_id` ASC, `replay_key` ASC, `version` ASC) USING BTREE,
  INDEX `idx_front_rebate_carry_list`(`company_id` ASC, `id` ASC) USING BTREE,
  INDEX `idx_front_rebate_carry_ad`(`company_id` ASC, `ad_account_id` ASC, `business_date` ASC) USING BTREE,
  INDEX `idx_front_rebate_carry_pool`(`company_id` ASC, `platform` ASC, `scope_type` ASC, `scope_id` ASC, `fund_type` ASC, `business_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '前返结转单' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_front_rebate_carry_lot
-- ----------------------------
DROP TABLE IF EXISTS `ledger_front_rebate_carry_lot`;
CREATE TABLE `ledger_front_rebate_carry_lot`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `carry_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '结转单号',
  `recharge_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '充值单号',
  `fund_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CASH' COMMENT '平台资金类型',
  `recharge_cent` bigint NOT NULL COMMENT '该笔充值金额（分）',
  `used_cent` bigint NOT NULL COMMENT '本次消耗吃掉的充值金额（分）',
  `carry_cent` bigint NOT NULL COMMENT '本次结转的前返（分）',
  `carry_cum_cent` bigint NOT NULL DEFAULT 0 COMMENT '该批次累计应结转（分），用于尾差审计',
  `platform_seqs` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '本次消耗对应的平台流水 ID，逗号分隔',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_front_rebate_carry_lot`(`company_id` ASC, `carry_no` ASC, `id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '前返结转 FIFO 明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_front_rebate_carry_scope
-- ----------------------------
DROP TABLE IF EXISTS `ledger_front_rebate_carry_scope`;
CREATE TABLE `ledger_front_rebate_carry_scope`  (
  `company_id` bigint NOT NULL COMMENT '账套 ID',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '台账平台名称',
  `scope_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资金范围类型',
  `scope_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台账户或钱包 ID',
  `auto_start_date` date NULL DEFAULT NULL COMMENT '自动结转接管业务日起点',
  PRIMARY KEY (`company_id`, `platform`, `scope_type`, `scope_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '前返结转账户执行锁' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_front_rebate_daily_retry
-- ----------------------------
DROP TABLE IF EXISTS `ledger_front_rebate_daily_retry`;
CREATE TABLE `ledger_front_rebate_daily_retry`  (
  `company_id` bigint NOT NULL,
  `business_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `scope_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `business_date` date NOT NULL,
  `agent_id` bigint NOT NULL,
  `wallet_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '腾讯钱包回放所用的绑定广告账户',
  `attempts` int NOT NULL DEFAULT 0,
  `next_retry_at` datetime NULL DEFAULT NULL COMMENT '为空表示停止自动重试，保留核对原因',
  `last_error` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  PRIMARY KEY (`company_id`, `business_type`, `scope_id`, `business_date`) USING BTREE,
  INDEX `idx_daily_retry_due`(`next_retry_at` ASC, `business_date` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '前返自动结转的账户日重试' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_front_rebate_lot
-- ----------------------------
DROP TABLE IF EXISTS `ledger_front_rebate_lot`;
CREATE TABLE `ledger_front_rebate_lot`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `recharge_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '充值单号',
  `original_recharge_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '原始内部充值单号',
  `customer_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '充值明细原始客户ID',
  `ad_account_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '广告账户标识',
  `ad_account_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台：巨量 / 腾讯 / 小红书 等',
  `fund_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'CASH' COMMENT '平台资金类型：CASH / GRANT / RETURN_GOODS',
  `scope_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'AD_ACCOUNT' COMMENT '分池范围类型：AD_ACCOUNT / SHARED_WALLET',
  `scope_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '分池范围标识；为空时等同 ad_account_id',
  `detail_id` bigint NULL DEFAULT NULL COMMENT '内部交易明细主键（trans_record_detail.id）；巨量批次幂等键',
  `detail_source` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'trans_record_detail' COMMENT '内部交易明细来源表，与平台及 detail_id 一起标识充值批次来源',
  `recharge_cent` bigint NOT NULL COMMENT '充值金额（分）',
  `rate_percent` decimal(8, 4) NOT NULL COMMENT '让利率（百分比，如 8.0000 表示 8%）',
  `rebate_cent` bigint NOT NULL COMMENT '让利总额（分）= 充值金额 × 让利率',
  `paid_cent` bigint NULL DEFAULT NULL COMMENT '客户实付（分）；让利 = 到账 − 实付',
  `rebate_type_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户返点政策类型，仅用于解释让利，不参与分池',
  `source` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'MANUAL' COMMENT '来源：MANUAL / OCEAN_RECHARGE / OPENING',
  `consumed_cent` bigint NOT NULL DEFAULT 0 COMMENT '已消耗的充值金额（分）',
  `carried_cent` bigint NOT NULL DEFAULT 0 COMMENT '已结转的前返（分）',
  `refund_cent` bigint NOT NULL DEFAULT 0 COMMENT '退款冲减本金（分）',
  `refund_rebate_cent` bigint NOT NULL DEFAULT 0 COMMENT '退款冲减让利（分）',
  `migrated_cent` bigint NOT NULL DEFAULT 0 COMMENT '跨账户迁出本金（分）',
  `migrated_rebate_cent` bigint NOT NULL DEFAULT 0 COMMENT '跨账户迁出让利（分）',
  `voucher` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易凭证图',
  `platform_seqs` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '归属的平台流水 ID，逗号分隔',
  `business_date` date NOT NULL COMMENT '充值业务日期',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登记时间',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '原充值代理商 ID',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '原充值客户备款资金池 public/private',
  `recovered_rebate_cent` bigint NOT NULL DEFAULT 0 COMMENT '追回冲减的累计在途返点，退差为负',
  `refund_anchor_used_cent` bigint NULL DEFAULT NULL COMMENT '最近退款应用时已结转的累计消耗本金（分）',
  `refund_anchor_carried_cent` bigint NULL DEFAULT NULL COMMENT '最近退款应用时的累计已结转返点（分）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_front_rebate_lot_no`(`company_id` ASC, `recharge_no` ASC) USING BTREE,
  UNIQUE INDEX `uk_front_rebate_lot_detail`(`company_id` ASC, `platform` ASC, `detail_source` ASC, `detail_id` ASC) USING BTREE,
  INDEX `idx_front_rebate_lot_ad`(`company_id` ASC, `ad_account_id` ASC, `business_date` ASC, `id` ASC) USING BTREE,
  INDEX `idx_front_rebate_lot_pool`(`company_id` ASC, `platform` ASC, `scope_type` ASC, `scope_id` ASC, `fund_type` ASC, `business_date` ASC, `id` ASC) USING BTREE,
  INDEX `idx_front_rebate_original_recharge`(`company_id` ASC, `original_recharge_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 18 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '前返在途台账（按充值单）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_front_rebate_lot_adjust
-- ----------------------------
DROP TABLE IF EXISTS `ledger_front_rebate_lot_adjust`;
CREATE TABLE `ledger_front_rebate_lot_adjust`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `recharge_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '充值单号',
  `detail_id` bigint NULL DEFAULT NULL COMMENT '内部交易明细主键',
  `adjust_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调整类型：REFUND / MIGRATE_OUT / OPENING',
  `business_date` date NOT NULL COMMENT '业务日期',
  `principal_cent` bigint NOT NULL DEFAULT 0 COMMENT '调整本金（分）',
  `rebate_cent` bigint NOT NULL DEFAULT 0 COMMENT '调整让利（分）',
  `source_key` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '来源标识：平台流水 ID 或内部单号',
  `replay_key` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '幂等键：调整类型|充值单号|业务日|来源标识',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登记时间',
  `replay_rebate_cent` bigint NULL DEFAULT NULL COMMENT '追回后退款重算前的回放返点，用于重跑核对（分）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_front_rebate_lot_adjust`(`company_id` ASC, `replay_key` ASC) USING BTREE,
  INDEX `idx_front_rebate_lot_adjust_lot`(`company_id` ASC, `recharge_no` ASC, `business_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '前返批次调整流水（退款冲减 / 迁移 / 期初）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_front_rebate_pause
-- ----------------------------
DROP TABLE IF EXISTS `ledger_front_rebate_pause`;
CREATE TABLE `ledger_front_rebate_pause`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台',
  `scope_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '分池范围类型',
  `scope_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '分池范围标识',
  `business_date` date NOT NULL COMMENT '业务日期',
  `reasons` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '暂停原因，逗号分隔',
  `platform_cost_cent` bigint NOT NULL DEFAULT 0 COMMENT '平台当日现金消耗（分）',
  `skipped_matched_cent` bigint NOT NULL DEFAULT 0 COMMENT '该日未入账的客户资金消耗（分）',
  `skipped_carry_cent` bigint NOT NULL DEFAULT 0 COMMENT '该日未入账的应结转前返（分）',
  `unknown_pool_cent` bigint NOT NULL DEFAULT 0 COMMENT '日终待核对资金池（分）',
  `task_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '触发任务号或操作人',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登记时间',
  `resolved_at` datetime NULL DEFAULT NULL COMMENT '后续结转复跑解除暂停的时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_front_rebate_pause`(`company_id` ASC, `platform` ASC, `scope_type` ASC, `scope_id` ASC, `business_date` ASC) USING BTREE,
  INDEX `idx_front_rebate_pause_date`(`company_id` ASC, `business_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 177 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '前返结转暂停日留痕' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_front_rebate_pending
-- ----------------------------
DROP TABLE IF EXISTS `ledger_front_rebate_pending`;
CREATE TABLE `ledger_front_rebate_pending`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台',
  `scope_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '分池范围类型',
  `scope_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '分池范围标识',
  `pending_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '待核对类型',
  `source` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '明细来源表或平台流水类型',
  `source_key` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '来源主键或平台流水 ID',
  `trans_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '内部交易单号',
  `amount_cent` bigint NULL DEFAULT NULL COMMENT '金额（分）',
  `business_date` date NULL DEFAULT NULL COMMENT '业务日期',
  `orig_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '原充值单号',
  `voucher` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '凭证图',
  `reason` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '异常原因',
  `candidate_seqs` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '候选平台流水 ID，逗号分隔',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登记时间',
  `resolved_at` datetime NULL DEFAULT NULL COMMENT '后续结转复跑关闭待核对的时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_front_rebate_pending`(`company_id` ASC, `platform` ASC, `scope_type` ASC, `scope_id` ASC, `pending_type` ASC, `source` ASC, `source_key` ASC) USING BTREE,
  INDEX `idx_front_rebate_pending_date`(`company_id` ASC, `scope_id` ASC, `business_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 83 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '前返结转待核对留痕' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_fund_adjustment
-- ----------------------------
DROP TABLE IF EXISTS `ledger_fund_adjustment`;
CREATE TABLE `ledger_fund_adjustment`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '调账申请主键',
  `company_id` bigint NOT NULL COMMENT '所属公司主键',
  `request_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调账申请号，同公司内唯一，审批通过后用作记账交易标识',
  `owner_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资金主体类型：customer 客户，partner 二代代理商',
  `owner_id` bigint NOT NULL COMMENT '资金主体主键，随主体类型表示客户或二代代理商',
  `account_id` bigint NOT NULL COMMENT '调账目标账户主键，对应 account.id',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '提交时的账户类型：客户备款、客户已用授信或二代预存备款',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '提交时的资金池：public 对公，private 对私，二代账户为空',
  `direction` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '调账方向：add 增加，deduct 减少',
  `amount_cent` bigint NOT NULL COMMENT '调账金额，单位为分，始终为正数',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '申请人填写的调账原因，落账时写入流水摘要',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '申请状态：pending 待审批，approved 已落账，rejected 已驳回',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '提交申请的用户标识',
  `applicant` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '提交时记录的申请人名称',
  `approver` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批时记录的审批人名称，待审批时为空',
  `approve_remark` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批人填写的意见，选填',
  `approved_at` datetime NULL DEFAULT NULL COMMENT '审批处理时间，通过和驳回均记录，待审批时为空',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '调账申请创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_fund_adjustment_request`(`company_id` ASC, `request_no` ASC) USING BTREE,
  INDEX `idx_fund_adjustment_owner`(`company_id` ASC, `owner_type` ASC, `owner_id` ASC, `id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '资金台账调账申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_migration_legs
-- ----------------------------
DROP TABLE IF EXISTS `ledger_migration_legs`;
CREATE TABLE `ledger_migration_legs`  (
  `old_table` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '期初数据来源旧表',
  `old_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '来源旧表记录主键',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '期初所属客户 ID',
  `agent_id` bigint NOT NULL DEFAULT 0 COMMENT '期初所属代理商 ID；非代理商分录为 0',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '期初所属资金池类型',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '期初分录对应的引擎账户类型',
  `side` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '期初分录记账方向',
  `amount` bigint NULL DEFAULT NULL COMMENT '期初分录金额，单位分',
  `entry_no` int NOT NULL COMMENT '同一来源记录下的分录序号',
  `account_id` bigint NULL DEFAULT NULL COMMENT '引擎账户 ID',
  `balance_after` bigint NULL DEFAULT NULL COMMENT '该笔分录登记后的账户余额，单位分',
  PRIMARY KEY (`old_table`, `old_id`, `entry_no`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '迁移期初腿留痕（单客户迁移与 V3 共用）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_order_route
-- ----------------------------
DROP TABLE IF EXISTS `ledger_order_route`;
CREATE TABLE `ledger_order_route`  (
  `company_id` bigint NOT NULL COMMENT '公司标识',
  `reserve_account_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '旧备款账户标识',
  `transaction_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '订单或审批单号',
  `ledger_route` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'legacy 旧账或 engine 新账',
  `frozen_cent` bigint NULL DEFAULT NULL COMMENT '登记冻结金额（分），经人工核对的存量单可为空',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '固定路由时间',
  PRIMARY KEY (`company_id`, `reserve_account_id`, `transaction_id`) USING BTREE,
  CONSTRAINT `ledger_order_route_chk_1` CHECK (`ledger_route` in (_utf8mb4'legacy',_utf8mb4'engine'))
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '订单冻结记账路由' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_posting_rejection
-- ----------------------------
DROP TABLE IF EXISTS `ledger_posting_rejection`;
CREATE TABLE `ledger_posting_rejection`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '记录主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `transaction_type` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类型，与模板一致',
  `transaction_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '业务交易标识',
  `error_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '拒绝错误码（ErrorCode 名，如 INSUFFICIENT_CREDIT）',
  `message` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '拒绝原因（超长截断）',
  `amount_cent` bigint NOT NULL DEFAULT 0 COMMENT '请求金额（分）',
  `customer_id` bigint NULL DEFAULT NULL COMMENT '客户主键',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金池 public / private',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '二代主键',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作人，仅审计',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '拒绝时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_rejection_tx`(`company_id` ASC, `transaction_type` ASC, `transaction_id` ASC) USING BTREE,
  INDEX `idx_rejection_created`(`created_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '记账拒绝留痕（只增不改）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_rebate_recover_adjustment
-- ----------------------------
DROP TABLE IF EXISTS `ledger_rebate_recover_adjustment`;
CREATE TABLE `ledger_rebate_recover_adjustment`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '落账后退差记录主键',
  `company_id` bigint NOT NULL COMMENT '所属账套 ID',
  `order_id` bigint NOT NULL COMMENT '产生退差的原追回单 ID',
  `trial_basis_id` bigint NOT NULL COMMENT '原单已经落账的逐笔计算依据 ID',
  `basis_claim_state` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'posted' COMMENT '原依据状态固定为 posted，用于校验退差只关联已落账依据',
  `trigger_source_system` varchar(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '触发退差的退款来源表或接口编码',
  `trigger_source_detail_id` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '触发退差的退款明细标识；与原依据及来源一起防止重复退差',
  `before_delta_cent` bigint NOT NULL COMMENT '本次退差前累计生效的净追回额（分）',
  `after_delta_cent` bigint NOT NULL COMMENT '本次退差后累计生效的净追回额（分）',
  `adjust_cent` bigint NOT NULL COMMENT '本次应退金额的绝对值（分）',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '退差状态：pending 待处理、posted 已落账、cancelled 已取消',
  `posting_id` bigint NULL DEFAULT NULL COMMENT '实际退差凭证关联 ID；未落账时为空',
  `posting_kind` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'adjustment' COMMENT '固定为 adjustment，用于限定关联凭证为退差凭证',
  `posting_direction` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'refund' COMMENT '固定为 refund，用于限定关联凭证方向为退回',
  `handled_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '退差处理操作人',
  `handled_at` datetime(6) NULL DEFAULT NULL COMMENT '退差处理时间',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '退差记录创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_rr_adjust_trigger`(`company_id` ASC, `trial_basis_id` ASC, `trigger_source_system` ASC, `trigger_source_detail_id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_adjust_posting`(`posting_id` ASC) USING BTREE,
  INDEX `idx_rr_adjust_order`(`company_id` ASC, `order_id` ASC, `status` ASC, `id` ASC) USING BTREE,
  INDEX `fk_rr_adjust_basis`(`company_id` ASC, `order_id` ASC, `basis_claim_state` ASC, `trial_basis_id` ASC) USING BTREE,
  INDEX `fk_rr_adjust_posting`(`company_id` ASC, `order_id` ASC, `posting_kind` ASC, `posting_direction` ASC, `posting_id` ASC) USING BTREE,
  CONSTRAINT `fk_rr_adjust_basis` FOREIGN KEY (`company_id`, `order_id`, `basis_claim_state`, `trial_basis_id`) REFERENCES `ledger_rebate_recover_trial_basis` (`company_id`, `order_id`, `claim_state`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_adjust_order` FOREIGN KEY (`company_id`, `order_id`) REFERENCES `ledger_rebate_recover_order` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_adjust_posting` FOREIGN KEY (`company_id`, `order_id`, `posting_kind`, `posting_direction`, `posting_id`) REFERENCES `ledger_rebate_recover_posting` (`company_id`, `order_id`, `posting_kind`, `direction`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `ck_rr_adjust_amount` CHECK ((`adjust_cent` > 0) and (`adjust_cent` = (`before_delta_cent` - `after_delta_cent`))),
  CONSTRAINT `ck_rr_adjust_posting` CHECK ((`basis_claim_state` = _utf8mb4'posted') and (`posting_kind` = _utf8mb4'adjustment') and (`posting_direction` = _utf8mb4'refund') and (((`status` in (_utf8mb4'pending',_utf8mb4'cancelled')) and (`posting_id` is null)) or ((`status` = _utf8mb4'posted') and (`posting_id` is not null) and (`handled_at` is not null) and (`handled_by` is not null))))
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点追回落账后退差' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_rebate_recover_order
-- ----------------------------
DROP TABLE IF EXISTS `ledger_rebate_recover_order`;
CREATE TABLE `ledger_rebate_recover_order`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '返点追回单主键',
  `company_id` bigint NOT NULL COMMENT '所属账套 ID',
  `order_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账套内唯一追回单号；V21 旧单落账时兼作业务交易标识',
  `customer_id` bigint NOT NULL COMMENT '被追回的客户 ID',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资金池：public 对公、private 对私、mixed 同时涉及对公和对私；实际落账按凭证明细分池',
  `recover_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '追回场景：fix 返点修正、update 更新复算、rule 未达规则',
  `total_cent` bigint NOT NULL COMMENT '净追回金额（分）；新版为应收减应退，正数为净应收，负数为净应退',
  `cost_cent` bigint NOT NULL COMMENT '返点成本净调整额（分）；正数追回，负数退回',
  `transit_cent` bigint NOT NULL COMMENT '前返在途净调整额（分）；正数追回，负数退回',
  `correct_rate` decimal(8, 4) NULL DEFAULT NULL COMMENT '原流程录入的正确返点率（百分比，如 5.0000 表示 5%）；新版计算参数见关联试算',
  `period_start` date NULL DEFAULT NULL COMMENT '返点修正的起始日期或未达规则的考核起始日期',
  `period_end` date NULL DEFAULT NULL COMMENT '返点修正或考核结束日期；原流程更新复算用作切换日期，新版切换日期见试算',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '追回申请原因',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '追回单状态；V21 使用 pending 待审批、approved 已落账、rejected 已驳回',
  `applicant` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '追回单提交人',
  `approver` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批操作人',
  `approve_remark` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批意见',
  `approved_at` datetime NULL DEFAULT NULL COMMENT '审批完成时间',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '追回单创建时间',
  `trial_id` bigint NULL DEFAULT NULL COMMENT '生成本单的试算快照 ID；V21 历史单为空',
  `receivable_cent` bigint NULL DEFAULT NULL COMMENT '新版单据的应收合计（分，非负）；旧单为空',
  `refundable_cent` bigint NULL DEFAULT NULL COMMENT '新版单据的应退合计（分，非负）；旧单为空',
  `confirmed_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '登记客户确认结果的系统操作人',
  `confirmed_at` datetime(6) NULL DEFAULT NULL COMMENT '登记客户确认的时间',
  `confirmation_ref` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户确认依据的编号或引用',
  `voided_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '单据作废操作人',
  `voided_at` datetime(6) NULL DEFAULT NULL COMMENT '单据作废时间',
  `void_reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '单据作废原因',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_recover_order_no`(`company_id` ASC, `order_no` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_order_company`(`company_id` ASC, `id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_order_trial`(`trial_id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_order_trial_owner`(`company_id` ASC, `customer_id` ASC, `trial_id` ASC, `id` ASC) USING BTREE,
  INDEX `idx_recover_order_list`(`company_id` ASC, `id` ASC) USING BTREE,
  INDEX `idx_recover_order_customer`(`company_id` ASC, `customer_id` ASC, `pool_type` ASC) USING BTREE,
  INDEX `idx_recover_order_status`(`company_id` ASC, `status` ASC) USING BTREE,
  CONSTRAINT `fk_rr_order_trial` FOREIGN KEY (`company_id`, `customer_id`, `trial_id`) REFERENCES `ledger_rebate_recover_trial` (`company_id`, `customer_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `ck_rr_order_trial_money` CHECK ((`trial_id` is null) or ((`pool_type` in (_utf8mb4'public',_utf8mb4'private',_utf8mb4'mixed')) and (`receivable_cent` is not null) and (`refundable_cent` is not null) and (`receivable_cent` >= 0) and (`refundable_cent` >= 0) and ((`receivable_cent` - `refundable_cent`) = `total_cent`) and ((`cost_cent` + `transit_cent`) = `total_cent`)))
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点追回单' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_rebate_recover_posting
-- ----------------------------
DROP TABLE IF EXISTS `ledger_rebate_recover_posting`;
CREATE TABLE `ledger_rebate_recover_posting`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '追回分池落账记录主键',
  `company_id` bigint NOT NULL COMMENT '所属账套 ID',
  `order_id` bigint NOT NULL COMMENT '对应的返点追回单 ID',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '实际落账资金池：public 对公、private 对私',
  `fund_account_id` bigint NOT NULL COMMENT '本次实际扣款或退款的备款账户 ID',
  `posting_kind` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '落账类型：initial 原单确认落账、adjustment 落账后退差',
  `direction` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资金调整方向：collect 追回、refund 退回',
  `amount_cent` bigint NOT NULL COMMENT '本笔扣退金额的绝对值（分）',
  `cost_delta_cent` bigint NOT NULL COMMENT '本笔实际返点成本调整额（分）；正数追回，负数退回',
  `transit_delta_cent` bigint NOT NULL COMMENT '本笔实际前返在途调整额（分）；正数追回，负数退回',
  `transaction_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账务引擎交易类型；与账套和交易标识一起查询总账分录',
  `transaction_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账务引擎业务交易标识',
  `posted_at` datetime(6) NOT NULL COMMENT '实际凭证落账时间',
  `initial_slot` tinyint GENERATED ALWAYS AS ((case when (`posting_kind` = _utf8mb4'initial') then 1 end)) STORED COMMENT '原单确认落账为 1，用于同一资金池和方向幂等；退差为空' NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_rr_posting_journal`(`company_id` ASC, `transaction_type` ASC, `transaction_id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_posting_owner`(`company_id` ASC, `order_id` ASC, `posting_kind` ASC, `direction` ASC, `id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_posting_initial`(`company_id` ASC, `order_id` ASC, `pool_type` ASC, `direction` ASC, `initial_slot` ASC) USING BTREE,
  INDEX `fk_rr_posting_fund`(`fund_account_id` ASC) USING BTREE,
  CONSTRAINT `fk_rr_posting_fund` FOREIGN KEY (`fund_account_id`) REFERENCES `account` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_posting_order` FOREIGN KEY (`company_id`, `order_id`) REFERENCES `ledger_rebate_recover_order` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `ck_rr_posting_money` CHECK ((`pool_type` in (_utf8mb4'public',_utf8mb4'private')) and (`posting_kind` in (_utf8mb4'initial',_utf8mb4'initial_transit',_utf8mb4'initial_fee',_utf8mb4'adjustment',_utf8mb4'rounding')) and (`direction` in (_utf8mb4'collect',_utf8mb4'refund')) and ((`posting_kind` <> _utf8mb4'adjustment') or (`direction` = _utf8mb4'refund')) and (`amount_cent` > 0) and (((`posting_kind` = _utf8mb4'rounding') and (`cost_delta_cent` = 0) and (`transit_delta_cent` = 0)) or ((`posting_kind` <> _utf8mb4'rounding') and ((`cost_delta_cent` + `transit_delta_cent`) = if((`direction` = _utf8mb4'collect'),`amount_cent`,-(`amount_cent`))) and (((`posting_kind` = _utf8mb4'initial_transit') and (`cost_delta_cent` = 0)) or ((`posting_kind` <> _utf8mb4'initial_transit') and (`transit_delta_cent` = 0))))))
) ENGINE = InnoDB AUTO_INCREMENT = 12 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点追回分池实际凭证' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_rebate_recover_trial
-- ----------------------------
DROP TABLE IF EXISTS `ledger_rebate_recover_trial`;
CREATE TABLE `ledger_rebate_recover_trial`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '试算快照主键',
  `company_id` bigint NOT NULL COMMENT '所属账套 ID',
  `customer_id` bigint NOT NULL COMMENT '本次试算对应的客户 ID',
  `request_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账套内试算请求幂等号；参数变更时使用新请求号',
  `recover_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '试算场景：fix 返点修正、update 更新复算、rule 未达规则',
  `period_start` date NULL DEFAULT NULL COMMENT '返点修正或考核的起始业务日期，含当天',
  `period_end` date NULL DEFAULT NULL COMMENT '返点修正或考核的结束业务日期，含当天',
  `cutoff_date` date NULL DEFAULT NULL COMMENT '更新复算取余额及批次结余的业务日期',
  `snapshot_at` datetime(6) NOT NULL COMMENT '本次试算取数的截止时间',
  `new_rebate_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '目标返点类型：cash_point 现金点、goods_point 货点、fee_total 服务费总金额、fee_recharge 服务费充值金额',
  `new_rebate_rate` decimal(8, 4) NULL DEFAULT NULL COMMENT '目标返点率（百分比，如 5.0000 表示 5%）；未达规则在逐笔依据记录目标率',
  `rule_adjust_points` decimal(8, 4) NULL DEFAULT NULL COMMENT '未达规则场景下调的百分点（如 2.0000 表示下调 2 个百分点）',
  `calc_version` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '试算公式及取整规则版本',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'ready' COMMENT '快照状态：ready 可生成单、superseded 已由新试算替代、ordered 已生成单',
  `created_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发起试算的操作人',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '试算快照创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_rr_trial_request`(`company_id` ASC, `request_no` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_trial_owner`(`company_id` ASC, `customer_id` ASC, `id` ASC) USING BTREE,
  INDEX `idx_rr_trial_customer`(`company_id` ASC, `customer_id` ASC, `created_at` ASC, `id` ASC) USING BTREE,
  CONSTRAINT `ck_rr_trial_parameters` CHECK ((((`recover_type` in (_utf8mb4'fix',_utf8mb4'rule')) and (`period_start` is not null) and (`period_end` is not null) and (`period_start` <= `period_end`) and (`cutoff_date` is null)) or ((`recover_type` = _utf8mb4'update') and (`cutoff_date` is not null) and (`period_start` is null) and (`period_end` is null))) and (((`recover_type` = _utf8mb4'rule') and (`rule_adjust_points` is not null) and (`rule_adjust_points` > 0) and (`new_rebate_type` is null) and (`new_rebate_rate` is null)) or ((`rule_adjust_points` is null) and (`new_rebate_rate` is not null) and (`new_rebate_rate` >= 0) and (((`new_rebate_type` is not null) and (`new_rebate_type` in (_utf8mb4'cash_point',_utf8mb4'goods_point',_utf8mb4'fee_total',_utf8mb4'fee_recharge'))) or ((`recover_type` = _utf8mb4'rule') and (`new_rebate_type` is null))) and ((`recover_type` <> _utf8mb4'rule') or (`new_rebate_rate` <= 100)) and ((`new_rebate_type` is null) or (`new_rebate_type` <> _utf8mb4'fee_total') or (`new_rebate_rate` < 100))))),
  CONSTRAINT `ck_rr_trial_status` CHECK (`status` in (_utf8mb4'ready',_utf8mb4'superseded',_utf8mb4'ordered'))
) ENGINE = InnoDB AUTO_INCREMENT = 38 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点追回试算快照' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_rebate_recover_trial_basis
-- ----------------------------
DROP TABLE IF EXISTS `ledger_rebate_recover_trial_basis`;
CREATE TABLE `ledger_rebate_recover_trial_basis`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '逐笔计算依据主键',
  `company_id` bigint NOT NULL COMMENT '所属账套 ID',
  `line_id` bigint NOT NULL COMMENT '所属试算行 ID',
  `order_id` bigint NULL DEFAULT NULL COMMENT '占用该依据的追回单 ID；作废释放后仍保留单据归属',
  `parent_basis_id` bigint NULL DEFAULT NULL COMMENT '退款所关联的同一试算行原充值或余额批次依据 ID',
  `source_kind` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '依据类型：recharge 原充值、refund 关联退款、balance 余额批次、consume 消耗',
  `source_system` varchar(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '受控的来源表或平台接口编码',
  `source_detail_id` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '来源明细唯一标识；与账套和来源编码一起定位源记录',
  `source_order_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '来源业务单号，用于查询和审计核对',
  `business_date` date NOT NULL COMMENT '来源记录归属的业务日期',
  `front_rebate_lot_id` bigint NULL DEFAULT NULL COMMENT '关联的前返 FIFO 充值批次 ID；未关联时为空',
  `old_rebate_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '原交易实际使用的返点类型快照',
  `old_rebate_rate` decimal(8, 4) NULL DEFAULT NULL COMMENT '原交易实际使用的返点率快照（百分比）',
  `new_rebate_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '本笔依据实际采用的新返点类型',
  `new_rebate_rate` decimal(8, 4) NULL DEFAULT NULL COMMENT '本笔依据实际采用的新返点率（百分比）',
  `gross_cent` bigint NOT NULL COMMENT '来源金额绝对值（分），退款方向由依据类型表示',
  `refunded_cent` bigint NOT NULL DEFAULT 0 COMMENT '本笔计算已纳入的关联退款合计（分）',
  `base_cent` bigint NOT NULL DEFAULT 0 COMMENT '应用新旧返点公式的计算基数（分）',
  `old_paid_cent` bigint NOT NULL DEFAULT 0 COMMENT '按原返点参数计算的实付金额（分）',
  `new_paid_cent` bigint NOT NULL DEFAULT 0 COMMENT '按新返点参数计算的实付金额（分）',
  `prior_adjusted_cent` bigint NOT NULL DEFAULT 0 COMMENT '当前基数上此前已落账的净调整额（分）',
  `delta_cent` bigint NOT NULL DEFAULT 0 COMMENT '本次净调整额（分），为新实付减原实付再减此前已落账调整额',
  `cost_delta_cent` bigint NOT NULL DEFAULT 0 COMMENT '本次净调整中计入返点成本的金额（分）；正数追回，负数退回',
  `transit_delta_cent` bigint NOT NULL DEFAULT 0 COMMENT '本次净调整中计入前返在途的金额（分）；正数追回，负数退回',
  `claim_key` varchar(191) CHARACTER SET ascii COLLATE ascii_bin NULL DEFAULT NULL COMMENT '规范化的可追回业务单元键；同一来源批次跨试算复用',
  `prior_posted_basis_id` bigint NULL DEFAULT NULL COMMENT '同一业务单元的上一次已落账依据 ID；首次追回为空',
  `claim_state` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'draft' COMMENT '依据占用状态：draft 未占用、reserved 已占用待落账、posted 已落账、released 已释放',
  `claimed_predecessor` bigint GENERATED ALWAYS AS ((case when (`claim_state` in (_utf8mb4'reserved',_utf8mb4'posted')) then coalesce(`prior_posted_basis_id`,0) end)) STORED COMMENT '防重复占用的前序依据键；0 为首次追回，空值表示未占用或已释放' NULL,
  `prior_claim_state` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci GENERATED ALWAYS AS ((case when (`prior_posted_basis_id` is not null) then _utf8mb4'posted' end)) STORED COMMENT '存在前序依据时固定为 posted，用于外键校验前序依据已落账' NULL,
  `anchor_used_cent` bigint NULL DEFAULT NULL COMMENT '追回确认时的累计已消耗本金',
  `anchor_carried_cent` bigint NULL DEFAULT NULL COMMENT '追回确认时的累计已结转返点',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_rr_basis_source`(`line_id` ASC, `source_kind` ASC, `source_system` ASC, `source_detail_id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_basis_line`(`company_id` ASC, `line_id` ASC, `id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_basis_order_state`(`company_id` ASC, `order_id` ASC, `claim_state` ASC, `id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_basis_claim_parent`(`company_id` ASC, `claim_key` ASC, `claim_state` ASC, `id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_basis_claim`(`company_id` ASC, `claim_key` ASC, `claimed_predecessor` ASC) USING BTREE,
  INDEX `idx_rr_basis_source_lookup`(`company_id` ASC, `source_system` ASC, `source_detail_id` ASC) USING BTREE,
  INDEX `idx_rr_basis_source_order`(`company_id` ASC, `source_order_no` ASC) USING BTREE,
  INDEX `fk_rr_basis_order`(`company_id` ASC, `order_id` ASC, `line_id` ASC) USING BTREE,
  INDEX `fk_rr_basis_refund_parent`(`company_id` ASC, `line_id` ASC, `parent_basis_id` ASC) USING BTREE,
  INDEX `fk_rr_basis_prev`(`company_id` ASC, `claim_key` ASC, `prior_claim_state` ASC, `prior_posted_basis_id` ASC) USING BTREE,
  INDEX `fk_rr_basis_lot`(`front_rebate_lot_id` ASC) USING BTREE,
  INDEX `idx_rr_basis_lot_anchor`(`company_id` ASC, `front_rebate_lot_id` ASC, `claim_state` ASC, `id` ASC) USING BTREE,
  CONSTRAINT `fk_rr_basis_line` FOREIGN KEY (`company_id`, `line_id`) REFERENCES `ledger_rebate_recover_trial_line` (`company_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_basis_lot` FOREIGN KEY (`front_rebate_lot_id`) REFERENCES `ledger_front_rebate_lot` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_basis_order` FOREIGN KEY (`company_id`, `order_id`, `line_id`) REFERENCES `ledger_rebate_recover_trial_line` (`company_id`, `order_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_basis_prev` FOREIGN KEY (`company_id`, `claim_key`, `prior_claim_state`, `prior_posted_basis_id`) REFERENCES `ledger_rebate_recover_trial_basis` (`company_id`, `claim_key`, `claim_state`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_basis_refund_parent` FOREIGN KEY (`company_id`, `line_id`, `parent_basis_id`) REFERENCES `ledger_rebate_recover_trial_basis` (`company_id`, `line_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `ck_rr_basis_claim` CHECK ((`claim_state` in (_utf8mb4'draft',_utf8mb4'reserved',_utf8mb4'posted',_utf8mb4'released')) and ((`prior_posted_basis_id` is null) or (`claim_key` is not null)) and (((`claim_state` = _utf8mb4'draft') and (`order_id` is null)) or ((`claim_state` <> _utf8mb4'draft') and (`order_id` is not null) and (`source_kind` <> _utf8mb4'refund') and (`claim_key` is not null) and (char_length(`claim_key`) > 0) and (`old_rebate_type` is not null) and (`old_rebate_rate` is not null) and (`new_rebate_type` is not null) and (`new_rebate_rate` is not null)))),
  CONSTRAINT `ck_rr_basis_money` CHECK ((`gross_cent` >= 0) and (`refunded_cent` >= 0) and (`refunded_cent` <= `gross_cent`) and (`base_cent` >= 0) and (`old_paid_cent` >= 0) and (`new_paid_cent` >= 0) and (`delta_cent` = (`cost_delta_cent` + `transit_delta_cent`)) and ((`source_kind` = _utf8mb4'refund') or (`delta_cent` = ((`new_paid_cent` - `old_paid_cent`) - `prior_adjusted_cent`)))),
  CONSTRAINT `ck_rr_basis_source` CHECK (((`source_kind` = _utf8mb4'refund') and (`parent_basis_id` is not null) and (`claim_key` is null) and (`prior_posted_basis_id` is null) and (`prior_adjusted_cent` = 0) and (`delta_cent` = 0) and (`cost_delta_cent` = 0) and (`transit_delta_cent` = 0)) or ((`source_kind` in (_utf8mb4'recharge',_utf8mb4'balance',_utf8mb4'consume')) and (`parent_basis_id` is null)))
) ENGINE = InnoDB AUTO_INCREMENT = 34 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点追回逐笔计算依据和同源追回占用' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_rebate_recover_trial_line
-- ----------------------------
DROP TABLE IF EXISTS `ledger_rebate_recover_trial_line`;
CREATE TABLE `ledger_rebate_recover_trial_line`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '平台账户与资金池试算行主键',
  `company_id` bigint NOT NULL COMMENT '所属账套 ID',
  `customer_id` bigint NOT NULL COMMENT '本次试算对应的客户 ID',
  `trial_id` bigint NOT NULL COMMENT '所属试算快照 ID',
  `order_id` bigint NULL DEFAULT NULL COMMENT '采纳本行的追回单 ID；未入单的行为空',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户所属投放平台代码',
  `account_kind` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台账户类型或业务线编码',
  `platform_account_ref` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '平台侧账户标识，按原值区分大小写',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资金池：public 对公、private 对私、unknown 归属待核对',
  `fund_account_id` bigint NULL DEFAULT NULL COMMENT '对应的客户备款账户 ID；待核对时可为空',
  `receivable_cent` bigint NOT NULL DEFAULT 0 COMMENT '本行应收合计（分，非负）',
  `refundable_cent` bigint NOT NULL DEFAULT 0 COMMENT '本行应退合计（分，非负）',
  `cost_delta_cent` bigint NOT NULL DEFAULT 0 COMMENT '本行返点成本净调整额（分）；正数追回，负数退回',
  `transit_delta_cent` bigint NOT NULL DEFAULT 0 COMMENT '本行前返在途净调整额（分）；正数追回，负数退回',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '试算行状态：eligible 可入单、blocked 已拦截、no_change 无调整',
  `block_reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '试算行无法入单的原因',
  `rounding_residual_cent` decimal(38, 24) NOT NULL DEFAULT 0.000000000000000000000000 COMMENT '该行精确追回金额减逐笔已舍入金额，单位为分',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_rr_line_scope`(`trial_id` ASC, `platform` ASC, `account_kind` ASC, `platform_account_ref` ASC, `pool_type` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_line_company`(`company_id` ASC, `id` ASC) USING BTREE,
  UNIQUE INDEX `uk_rr_line_order_owner`(`company_id` ASC, `order_id` ASC, `id` ASC) USING BTREE,
  INDEX `idx_rr_line_order`(`company_id` ASC, `order_id` ASC, `id` ASC) USING BTREE,
  INDEX `fk_rr_line_order`(`company_id` ASC, `customer_id` ASC, `trial_id` ASC, `order_id` ASC) USING BTREE,
  INDEX `fk_rr_line_fund`(`fund_account_id` ASC) USING BTREE,
  CONSTRAINT `fk_rr_line_fund` FOREIGN KEY (`fund_account_id`) REFERENCES `account` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_line_order` FOREIGN KEY (`company_id`, `customer_id`, `trial_id`, `order_id`) REFERENCES `ledger_rebate_recover_order` (`company_id`, `customer_id`, `trial_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_rr_line_trial` FOREIGN KEY (`company_id`, `customer_id`, `trial_id`) REFERENCES `ledger_rebate_recover_trial` (`company_id`, `customer_id`, `id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `ck_rr_line_money` CHECK ((`pool_type` in (_utf8mb4'public',_utf8mb4'private',_utf8mb4'unknown')) and (`receivable_cent` >= 0) and (`refundable_cent` >= 0) and ((`receivable_cent` - `refundable_cent`) = (`cost_delta_cent` + `transit_delta_cent`))),
  CONSTRAINT `ck_rr_line_status` CHECK ((`status` in (_utf8mb4'eligible',_utf8mb4'blocked',_utf8mb4'no_change')) and ((`status` <> _utf8mb4'blocked') or (`block_reason` is not null)) and ((`order_id` is null) or (`status` = _utf8mb4'eligible')) and ((`status` <> _utf8mb4'eligible') or ((`pool_type` <> _utf8mb4'unknown') and (`fund_account_id` is not null))))
) ENGINE = InnoDB AUTO_INCREMENT = 48 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点追回试算行（平台账户与资金池）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_service_fee_source
-- ----------------------------
DROP TABLE IF EXISTS `ledger_service_fee_source`;
CREATE TABLE `ledger_service_fee_source`  (
  `company_id` bigint NOT NULL COMMENT '账套 ID',
  `source_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'RECHARGE 或 REFUND',
  `order_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '原业务记账单号',
  `amount_cent` bigint NOT NULL COMMENT '经原凭证校验的服务费，单位为分',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '登记时间',
  PRIMARY KEY (`company_id`, `source_type`, `order_no`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '服务费原凭证去重' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_statement
-- ----------------------------
DROP TABLE IF EXISTS `ledger_statement`;
CREATE TABLE `ledger_statement`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `statement_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '对账单编号：ST-起始日期-截止日期-客户主键-资金池（PUB / PRI）',
  `customer_id` bigint NOT NULL COMMENT '客户主键',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资金池：public / private',
  `period_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账期类型：month 自然月 / custom 自定义区间',
  `period_from` date NOT NULL COMMENT '账期起始日（含）',
  `period_to` date NOT NULL COMMENT '账期截止日（含）',
  `credit_limit` bigint NOT NULL DEFAULT 0 COMMENT '生成时的授信额度（分）',
  `prepaid_open` bigint NOT NULL DEFAULT 0 COMMENT '期初资金余额（分）',
  `prepaid_close` bigint NOT NULL DEFAULT 0 COMMENT '期末资金余额（分）',
  `credit_open` bigint NOT NULL DEFAULT 0 COMMENT '期初授信已用（分）',
  `credit_close` bigint NOT NULL DEFAULT 0 COMMENT '期末授信已用（分）',
  `generated_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '制单人',
  `exported` tinyint NOT NULL DEFAULT 0 COMMENT '0 未导出（待导出）/ 1 已导出，可重复导出',
  `exported_at` datetime NULL DEFAULT NULL COMMENT '最近一次导出时间',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '生成时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_statement_period`(`company_id` ASC, `customer_id` ASC, `pool_type` ASC, `period_from` ASC, `period_to` ASC) USING BTREE,
  UNIQUE INDEX `uk_statement_no`(`company_id` ASC, `statement_no` ASC) USING BTREE,
  INDEX `idx_statement_list`(`company_id` ASC, `id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户对账单' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_statement_line
-- ----------------------------
DROP TABLE IF EXISTS `ledger_statement_line`;
CREATE TABLE `ledger_statement_line`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `statement_id` bigint NOT NULL COMMENT '对账单主键',
  `line_no` int NOT NULL COMMENT '行号，从 1 开始',
  `biz_date` date NOT NULL COMMENT '业务日期',
  `transaction_type` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类型，与 account_journal 一致',
  `transaction_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '业务交易标识',
  `amount_cent` bigint NOT NULL DEFAULT 0 COMMENT '交易金额（分），取该凭证的借方合计',
  `fund_delta` bigint NOT NULL DEFAULT 0 COMMENT '资金增减（分）：正数增加、负数减少',
  `credit_delta` bigint NOT NULL DEFAULT 0 COMMENT '授信已用增减（分）：正数多用、负数归还',
  `prepaid_balance` bigint NOT NULL DEFAULT 0 COMMENT '本行记完后的资金余额（分）',
  `credit_balance` bigint NOT NULL DEFAULT 0 COMMENT '本行记完后的授信已用（分）',
  `operator` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '操作人，取自流水',
  `note` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '生成对账单时保存的流水摘要',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_statement_line`(`statement_id` ASC, `line_no` ASC) USING BTREE,
  INDEX `idx_statement_line_stmt`(`statement_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '客户对账单明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ledger_transfer_apply
-- ----------------------------
DROP TABLE IF EXISTS `ledger_transfer_apply`;
CREATE TABLE `ledger_transfer_apply`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `request_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '请求号（前端生成），审批通过后作为引擎业务交易标识',
  `from_customer_id` bigint NOT NULL COMMENT '转出客户主键',
  `to_customer_id` bigint NOT NULL COMMENT '转入客户主键',
  `pool_type` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资金池：public / private',
  `amount_cent` bigint NOT NULL COMMENT '互转金额（分）',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '互转原因',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'pending 待审批 / approved 已完成 / rejected 已驳回',
  `applicant` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '提交人',
  `approver` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批人；提交即完成的为提交人',
  `approve_remark` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批意见',
  `approved_at` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_transfer_apply_request`(`company_id` ASC, `request_no` ASC) USING BTREE,
  INDEX `idx_transfer_apply_list`(`company_id` ASC, `id` ASC) USING BTREE,
  INDEX `idx_transfer_apply_customer`(`company_id` ASC, `from_customer_id` ASC, `to_customer_id` ASC) USING BTREE,
  INDEX `idx_transfer_apply_status`(`company_id` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '备款互转申请单' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for legacy_writeback_pending
-- ----------------------------
DROP TABLE IF EXISTS `legacy_writeback_pending`;
CREATE TABLE `legacy_writeback_pending`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '待补写旧账记录主键',
  `company_id` bigint NOT NULL COMMENT '公司标识',
  `kind` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'customer_detail / customer_balance / partner_balance / bill / bill_reverse / credit_snapshot',
  `dedup_key` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '同一笔旧账写入的幂等键',
  `payload` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '被跳过的旧账写入内容（JSON）',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '停写期间登记时间',
  `applied_at` datetime NULL DEFAULT NULL COMMENT '回退补账完成时间；为空表示仍待补账',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_pending_dedup`(`company_id` ASC, `dedup_key` ASC) USING BTREE,
  INDEX `idx_pending_unapplied`(`company_id` ASC, `applied_at` ASC, `id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '停写期间待补账的旧账写入' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for littleredbook_acct_apply
-- ----------------------------
DROP TABLE IF EXISTS `littleredbook_acct_apply`;
CREATE TABLE `littleredbook_acct_apply`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `approval_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批id',
  `approval_status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批状态',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `respons_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户负责人',
  `respons_dept_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户负责人部门',
  `platform_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '营销平台',
  `agent_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '代理商',
  `medium_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户媒介',
  `acct_info` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户信息',
  `acct_subject` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户主体',
  `acct_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '小红书账户名称',
  `email` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户邮件',
  `son_acct_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账号名称',
  `screenshot` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '截图',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书开户申请表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for message_group_info
-- ----------------------------
DROP TABLE IF EXISTS `message_group_info`;
CREATE TABLE `message_group_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `extend_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '扩展字段',
  `message_type_id` int NULL DEFAULT NULL COMMENT '消息类型id',
  `group_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群id',
  `group_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `platform_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 33 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '群消息绑定信息' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for message_platform
-- ----------------------------
DROP TABLE IF EXISTS `message_platform`;
CREATE TABLE `message_platform`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '类型名称',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '消息平台表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for message_type
-- ----------------------------
DROP TABLE IF EXISTS `message_type`;
CREATE TABLE `message_type`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `message_type_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '消息类型名称',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '消息类型' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_acct_apply
-- ----------------------------
DROP TABLE IF EXISTS `ocean_acct_apply`;
CREATE TABLE `ocean_acct_apply`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `approvaler` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批人',
  `approval_status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审批状态 1，通过 2，拒绝',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `medium_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户媒介',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商id',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `acct_subject` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户主体',
  `shop_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '店铺id',
  `shop_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '店铺名称',
  `public_validate_method` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '对公验证方式 1.给客户打款 2. 人脸识别 3.关联验证 4.一键复用 5.客户给平台打款',
  `acct_industry` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户行业',
  `put_content` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '投放内容',
  `legal_person_phone` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '法人电话',
  `acct_email` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户邮件',
  `remark` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 64 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量开户开户申请表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_acct_apply_files
-- ----------------------------
DROP TABLE IF EXISTS `ocean_acct_apply_files`;
CREATE TABLE `ocean_acct_apply_files`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `apply_id` bigint NULL DEFAULT NULL COMMENT '开户申请id',
  `type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '类型，1开户资质，2行业资质',
  `file_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文件地址',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 98 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量开户开户关联文件' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_adv_subscription_record
-- ----------------------------
DROP TABLE IF EXISTS `ocean_adv_subscription_record`;
CREATE TABLE `ocean_adv_subscription_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `agent_id` bigint NOT NULL COMMENT '系统代理商ID',
  `app_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '巨量开放平台应用ID',
  `auth_type_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'OCEAN_AD/OCEAN_QIANCHUAN',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'AD/QIANCHUAN',
  `core_user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '巨量核心用户ID',
  `subscribe_task_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'Adv订阅任务ID',
  `advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '广告账户ID',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称快照',
  `managed_flag` tinyint NOT NULL DEFAULT 1 COMMENT '是否由本系统维护：0否，1是',
  `desired_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '期望状态',
  `actual_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开放平台实际状态',
  `sync_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'SUCCESS/PENDING/FAILED/IGNORED',
  `last_operation` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT 'SUBSCRIBE/UNSUBSCRIBE/CHECK',
  `record_source` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT 'SYNC_CREATED/REMOTE_ADOPTED/REMOTE_UNMANAGED',
  `retry_count` int NOT NULL DEFAULT 0,
  `last_error_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `last_error_message` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `last_sync_time` datetime NULL DEFAULT NULL,
  `first_subscribe_time` datetime NULL DEFAULT NULL,
  `last_subscribe_time` datetime NULL DEFAULT NULL,
  `last_unsubscribe_time` datetime NULL DEFAULT NULL,
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `deleted` tinyint NOT NULL DEFAULT 1 COMMENT '0不可用，1可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_ocean_adv_subscription`(`agent_id` ASC, `app_id` ASC, `auth_type_code` ASC, `account_type` ASC, `core_user_id` ASC, `subscribe_task_id` ASC, `advertiser_id` ASC) USING BTREE,
  INDEX `idx_ocean_adv_subscription_account`(`advertiser_id` ASC) USING BTREE,
  INDEX `idx_ocean_adv_subscription_status`(`sync_status` ASC, `update_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量Adv账户订阅维护记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_advertiser_info
-- ----------------------------
DROP TABLE IF EXISTS `ocean_advertiser_info`;
CREATE TABLE `ocean_advertiser_info`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NOT NULL COMMENT '广告主id',
  `advertiser_name` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `advertiser_status` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `first_industry_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '一级行业名称',
  `second_industry_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '二级行业名称',
  `ad_create_time` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主账户创建时间',
  `bind_time` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主账户与代理商账户的绑定时间',
  `self_operation_tag` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户报备类型',
  `first_agent_company_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '一代代理商公司名称',
  `first_agent_company_id` bigint NULL DEFAULT NULL COMMENT '一代代理商公司ID',
  `first_agent_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '一级代理商账户名称',
  `first_agent_id` bigint NULL DEFAULT NULL COMMENT '一级代理商账户ID',
  `adv_company_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主公司名称',
  `adv_company_id` bigint NULL DEFAULT NULL COMMENT '广告主公司ID',
  `customer_sale_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '直客销售名称',
  `auth_expire_date` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '对公认证过期时间  ',
  `contact_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `optimizer_id` bigint NULL DEFAULT NULL COMMENT '竞价权限负责人id',
  `optimizer_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '竞价权限负责人姓名',
  `collaborators` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `brand_optimizer_id` bigint NULL DEFAULT NULL COMMENT '品牌权限负责人id',
  `brand_optimizer_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '品牌权限负责人姓名',
  `brand_collaborators` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `sale_id` bigint NULL DEFAULT NULL,
  `sale_name` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量广告主信息' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_history
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_history`;
CREATE TABLE `ocean_consume_history`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NULL DEFAULT NULL,
  `agent_id` bigint NULL DEFAULT NULL,
  `advertiser_id` bigint NOT NULL,
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '广告账户名称',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `date_str` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `grant_cost` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '赠款消耗',
  `not_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1409 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '历史巨量消耗' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report`;
CREATE TABLE `ocean_consume_report`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2025-05
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2025-05`;
CREATE TABLE `ocean_consume_report_2025-05`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ocean_consume_report_2025-06
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2025-06`;
CREATE TABLE `ocean_consume_report_2025-06`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ocean_consume_report_2025-07
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2025-07`;
CREATE TABLE `ocean_consume_report_2025-07`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2025-08
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2025-08`;
CREATE TABLE `ocean_consume_report_2025-08`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2025-09
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2025-09`;
CREATE TABLE `ocean_consume_report_2025-09`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2025-10
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2025-10`;
CREATE TABLE `ocean_consume_report_2025-10`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '账户分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for ocean_consume_report_2025-11
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2025-11`;
CREATE TABLE `ocean_consume_report_2025-11`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '账户分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2025-12
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2025-12`;
CREATE TABLE `ocean_consume_report_2025-12`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '账户分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-01
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-01`;
CREATE TABLE `ocean_consume_report_2026-01`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '账户分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-02
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-02`;
CREATE TABLE `ocean_consume_report_2026-02`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-03
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-03`;
CREATE TABLE `ocean_consume_report_2026-03`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-04
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-04`;
CREATE TABLE `ocean_consume_report_2026-04`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-05
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-05`;
CREATE TABLE `ocean_consume_report_2026-05`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-06
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-06`;
CREATE TABLE `ocean_consume_report_2026-06`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-07
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-07`;
CREATE TABLE `ocean_consume_report_2026-07`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-08
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-08`;
CREATE TABLE `ocean_consume_report_2026-08`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-09
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-09`;
CREATE TABLE `ocean_consume_report_2026-09`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-10
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-10`;
CREATE TABLE `ocean_consume_report_2026-10`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-11
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-11`;
CREATE TABLE `ocean_consume_report_2026-11`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2026-12
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2026-12`;
CREATE TABLE `ocean_consume_report_2026-12`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_consume_report_2027-01
-- ----------------------------
DROP TABLE IF EXISTS `ocean_consume_report_2027-01`;
CREATE TABLE `ocean_consume_report_2027-01`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `company_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `first_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '总消耗',
  `grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '赠款消耗',
  `no_grant_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '非赠款消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `acct_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE,
  INDEX `index_cust_id`(`cust_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for ocean_industry_info
-- ----------------------------
DROP TABLE IF EXISTS `ocean_industry_info`;
CREATE TABLE `ocean_industry_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `open_industry_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '第三方行业id',
  `industry_name` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业名称',
  `pid` bigint NOT NULL DEFAULT 0,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 410 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量行业' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for one_stop_auth_info
-- ----------------------------
DROP TABLE IF EXISTS `one_stop_auth_info`;
CREATE TABLE `one_stop_auth_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `auth_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '授权类型code',
  `auth_account` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '授权账户',
  `account_owner` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账号所属人',
  `auth_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '授权状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 28 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '一站式授权' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for pay_record_approval
-- ----------------------------
DROP TABLE IF EXISTS `pay_record_approval`;
CREATE TABLE `pay_record_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `uploader` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '上传人用户id',
  `upload_time` datetime NOT NULL COMMENT '上传时间',
  `file_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '上传文件名称',
  `received_starttime` datetime NULL DEFAULT NULL COMMENT '到账开始时间',
  `received_endtime` datetime NULL DEFAULT NULL COMMENT '到账结束时间 ',
  `match_status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '匹配状态 1 处理中，2 已完成',
  `match_success_count` int NULL DEFAULT 0 COMMENT '匹配成功数量 ',
  `match_fail_count` int NULL DEFAULT 0 COMMENT '匹配失败数量 ',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '客户对公打款审核记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for pay_record_bill_event
-- ----------------------------
DROP TABLE IF EXISTS `pay_record_bill_event`;
CREATE TABLE `pay_record_bill_event`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '打款旧账单事件主键',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款记录标识，写入旧账单 tran_id',
  `tran_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '旧账单类型',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属客户',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '旧备款账户',
  `tran_in_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '转入账户标识',
  `tran_in_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '转入账户名称',
  `tran_out_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '转出账户标识',
  `tran_out_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '转出账户名称',
  `tran_amount` decimal(14, 2) NOT NULL COMMENT '交易金额',
  `truth_amount` decimal(14, 2) NOT NULL COMMENT '实付金额',
  `tran_content` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '交易内容',
  `platform_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'WAITING_FUNDS' COMMENT 'WAITING_FUNDS 待资金加款 / READY 可消费 / PROCESSING 消费中 / DONE 已写旧账单或已登记待补账',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '事件登记时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '状态变更时间',
  `attempt` int NOT NULL DEFAULT 0 COMMENT '消费失败重试次数',
  `next_retry_at` datetime NULL DEFAULT NULL COMMENT '下次可重试时间',
  `last_error` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '最近一次失败原因',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_pay_record_bill_event`(`pay_record_id` ASC, `tran_code` ASC) USING BTREE,
  INDEX `idx_pay_record_bill_status`(`status` ASC, `id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '对公打款认领的旧账单事件' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for payment_application_approval
-- ----------------------------
DROP TABLE IF EXISTS `payment_application_approval`;
CREATE TABLE `payment_application_approval`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NULL DEFAULT NULL,
  `cust_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `pay_account_id` bigint NOT NULL COMMENT '我司打款账户记录id',
  `pay_bank_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款账户号',
  `pay_bank_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `pay_opening_bank` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `pay_opening_bank_num` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `pay_business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `recipient_account_id` bigint NOT NULL COMMENT '客户收款账户记录id',
  `recipient_bank_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `recipient_bank_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `recipient_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款名称',
  `recipient_business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `reserve_acct_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `amount` decimal(10, 2) NULL DEFAULT NULL COMMENT '金额',
  `tax_point` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '税点',
  `actual_amount` decimal(10, 2) NULL DEFAULT NULL COMMENT '实付金额',
  `invoice_file` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `payment_cause` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `contract_ids` varchar(300) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `invoice_num` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '发票号码',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `approval_time` datetime NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '付款申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for performance_acct_cost
-- ----------------------------
DROP TABLE IF EXISTS `performance_acct_cost`;
CREATE TABLE `performance_acct_cost`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `acct_total_cost` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '账户总消耗',
  `acct_total_cost_yearonyear` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '账户总消耗同比',
  `acct_total_cost_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '账户总消耗环比',
  `platform_id` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '平台id',
  `acct_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类',
  `user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT 'userid',
  `period_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '统计周期 yesterday,thisWeek,lastWeek,thisMonth,lastMonth',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '所属公司',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '业务统计账户消耗' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for performance_data_overview
-- ----------------------------
DROP TABLE IF EXISTS `performance_data_overview`;
CREATE TABLE `performance_data_overview`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `new_subject_count` int NULL DEFAULT 0 COMMENT '新开主体数',
  `last_period_new_subject_count` int NULL DEFAULT 0 COMMENT '上一周期新开主体数',
  `new_subject_count_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新开主体数环比',
  `new_acct_count` int NULL DEFAULT 0 COMMENT '新开账户数',
  `last_period_new_acct_count` int NULL DEFAULT 0 COMMENT '上一周期新开账户数',
  `new_acct_count_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新开账户数环比',
  `new_business_opp_count` int NULL DEFAULT 0 COMMENT '新增商机数',
  `last_period_new_business_opp_count` int NULL DEFAULT 0 COMMENT '上一周期新增商机数',
  `new_business_opp_count_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新增商机数环比',
  `firt_recharge_subject_count` int NULL DEFAULT 0 COMMENT '首冲主体数',
  `last_period_firt_recharge_subject_count` int NULL DEFAULT 0 COMMENT '上一周期首充主体数',
  `firt_recharge_subject_count_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '上一周期首充主体环比',
  `acct_total_cost` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '账户总消耗',
  `last_period_acct_total_cost` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '上一周期账户总消耗',
  `acct_total_cost_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '账户总消耗环比',
  `platform_id` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '平台id',
  `user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '用户id',
  `period_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '统计周期 ，today,yesterday,thisWeek,thisMonth',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '所属公司',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '业务统计数据概览' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for performance_first_recharge_subject
-- ----------------------------
DROP TABLE IF EXISTS `performance_first_recharge_subject`;
CREATE TABLE `performance_first_recharge_subject`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `firt_recharge_subject_count` int NULL DEFAULT 0 COMMENT '首充客户主体数',
  `firt_recharge_subject_count_yearonyear` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '首充客户主体同比',
  `firt_recharge_subject_count_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '首充客户主体环比',
  `platform_id` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '平台id',
  `acct_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类',
  `user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '用户id',
  `period_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '统计周期 ，today,yesterday,thisWeek,lastWeek,thisMonth,lastMonth',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '所属公司',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '业务统计首充客户主体' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for performance_new_acct
-- ----------------------------
DROP TABLE IF EXISTS `performance_new_acct`;
CREATE TABLE `performance_new_acct`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `new_acct_count` int NULL DEFAULT 0 COMMENT '新开主体数',
  `new_acct_count_yearonyear` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新开主体同比',
  `new_acct_count_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新开主体环比',
  `platform_id` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '平台id',
  `acct_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类',
  `user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '用户id',
  `period_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '统计周期 ，today,yesterday,thisWeek,lastWeek,thisMonth,lastMonth',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '所属公司',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '业务统计新开账户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for performance_new_subject
-- ----------------------------
DROP TABLE IF EXISTS `performance_new_subject`;
CREATE TABLE `performance_new_subject`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `new_subject_count` int NULL DEFAULT 0 COMMENT '新开主体数',
  `new_subject_count_yearonyear` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新开主体同比',
  `new_subject_count_monthonmonth` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '首充客户主体环比',
  `platform_id` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '平台id',
  `acct_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类',
  `user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '用户id',
  `period_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '统计周期 ，today,yesterday,thisWeek,lastWeek,thisMonth,lastMonth',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '所属公司',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '业务统计首充客户主体' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for performance_user
-- ----------------------------
DROP TABLE IF EXISTS `performance_user`;
CREATE TABLE `performance_user`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '用户id',
  `user_name` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '用户名',
  `role` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '身份 1 商务 2 媒介',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '所属公司',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '业务统计人员表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for platform_account
-- ----------------------------
DROP TABLE IF EXISTS `platform_account`;
CREATE TABLE `platform_account`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '记录主键',
  `company_id` bigint NOT NULL COMMENT '公司主键',
  `agent_id` bigint NOT NULL COMMENT '我方代理商 ID，一个代理商挂多条业务线；0 = 全局',
  `platform_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台代码 oceanengine / tencent / xiaohongshu',
  `platform_scope` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '层级结构 account=账户分类结构 / wallet=钱包桶结构（编码待确认 G-8）',
  `platform_external_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台账户标识：账户结构 = 业务线 ID；钱包结构 = 大钱包 ID',
  `account_category` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'default' COMMENT '账户分类代码：巨量引擎 AD(巨量广告/信息流)/QIANCHUAN(巨量千川)/LOCAL(本地推)/STAR(巨量星图)；小红书/腾讯及钱包行固定 default',
  `wallet_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '钱包的业务线 ad_only / ecp_only / local_only / ad_shared；账户行为空',
  `platform_fund_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '平台资金类型原始编码，不翻译；一行一个资金类型',
  `external_balance` bigint NOT NULL DEFAULT 0 COMMENT '平台接口返回的可用余额快照（分）',
  `fetched_at` datetime NULL DEFAULT NULL COMMENT '同步时间，判断余额是否过期',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_platform_account`(`agent_id` ASC, `platform_code` ASC, `platform_external_id` ASC, `platform_fund_type` ASC, `account_category` ASC) USING BTREE,
  INDEX `idx_platform_account_lookup`(`company_id` ASC, `agent_id` ASC) USING BTREE,
  INDEX `idx_platform_account_category`(`company_id` ASC, `agent_id` ASC, `platform_code` ASC, `platform_scope` ASC, `account_category` ASC, `platform_fund_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 179 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '平台账户（同步只读快照，不作为分录一方）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for platform_fund_type
-- ----------------------------
DROP TABLE IF EXISTS `platform_fund_type`;
CREATE TABLE `platform_fund_type`  (
  `fund_type_id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '平台：oceanengine 巨量引擎，xiaohongshu 小红书，tencent 腾讯广告',
  `fund_type_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '平台原生编码，如 PREPAY_BIDDING、FUND_TYPE_CASH；落 account.platform_fund_type 的就是本列值',
  `fund_type_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '平台原生名称，如竞价预付、现金账户、赠送账户',
  `fin_category` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '财务分类：cash 现金，grant 赠款，credit 授信，coupon 代金券，other 其他；仅用于对账与按性质汇总，不参与会计属性判定',
  `account_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '映射的一代账户类型：agent1_cash / agent1_grant / agent1_credit / agent1_coupon / agent1_other；由映射确定，不允许手填不一致的值',
  `sort_no` int NOT NULL DEFAULT 0 COMMENT '排序号',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'enabled' COMMENT '状态：enabled 启用，disabled 停用',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注：特殊映射规则、历史沿革等',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`fund_type_id`) USING BTREE,
  UNIQUE INDEX `uk_platform_code`(`platform` ASC, `fund_type_code` ASC) USING BTREE,
  INDEX `idx_account_type`(`account_type` ASC) USING BTREE,
  INDEX `idx_fin_category`(`fin_category` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 55 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '平台原生资金类型映射字典' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for platform_info
-- ----------------------------
DROP TABLE IF EXISTS `platform_info`;
CREATE TABLE `platform_info`  (
  `id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'id',
  `platform_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台名称',
  `order_num` int NULL DEFAULT NULL COMMENT '排序',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '营销平台表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for platform_transfer
-- ----------------------------
DROP TABLE IF EXISTS `platform_transfer`;
CREATE TABLE `platform_transfer`  (
  `id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '主键',
  `tran_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `advertiser_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `platform` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '营销平台',
  `platform_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '营销平台id',
  `agent` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商',
  `agent_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商id',
  `account_class` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类',
  `account_class_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类id',
  `industry_class` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类',
  `industry_class_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类id',
  `system_tag` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '系统标签',
  `cust_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `reserve_fund` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `pre_return_amount` decimal(24, 4) NULL DEFAULT NULL COMMENT '返点前金额',
  `post_return_amount` decimal(24, 4) NULL DEFAULT NULL COMMENT '返点后金额',
  `return_point` decimal(24, 4) NULL DEFAULT NULL COMMENT '返点',
  `return_point_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` varchar(90) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '1.转出，2.转入，3.充值，4.退款',
  `tran_status` varchar(90) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易状态',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `tran_voucher` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `medium_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '媒介名称',
  `medium_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '媒介ID',
  `phone` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '媒介手机号',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '记录状态 0 不可用，1 可用',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商名称',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '平台转账交易' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for platform_transfer_detail
-- ----------------------------
DROP TABLE IF EXISTS `platform_transfer_detail`;
CREATE TABLE `platform_transfer_detail`  (
  `id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '主键',
  `platform_tran_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '平台转账交易id',
  `tran_out_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出或者退款关联id',
  `reserve_fund_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `pre_return_amount` decimal(24, 4) NULL DEFAULT NULL COMMENT '返点前金额',
  `post_return_amount` decimal(24, 4) NULL DEFAULT NULL COMMENT '返点后金额',
  `return_point` decimal(24, 4) NULL DEFAULT NULL COMMENT '返点',
  `return_point_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型',
  `creater` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '创建人',
  `updater` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '更新人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
  `status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '记录状态 0 不可用，1 可用',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '平台转账交易明细表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_info
-- ----------------------------
DROP TABLE IF EXISTS `rebate_info`;
CREATE TABLE `rebate_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `acct_type_id` bigint NOT NULL COMMENT '账户分类id',
  `acct_type_rule_id` bigint NOT NULL COMMENT '账户分类规则id',
  `industry_type_id` bigint NOT NULL COMMENT '行业分类id',
  `system_tag_id` bigint NOT NULL COMMENT '系统标签id',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'xxxxx' COMMENT '生效状态',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除  1.正常 0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 56 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_insert_approval
-- ----------------------------
DROP TABLE IF EXISTS `rebate_insert_approval`;
CREATE TABLE `rebate_insert_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户id',
  `effective_type` int NULL DEFAULT NULL COMMENT '1.立即生效，2.指定时间',
  `effective_time` datetime NULL DEFAULT NULL,
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 43 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '新增' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_insert_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `rebate_insert_approval_detail`;
CREATE TABLE `rebate_insert_approval_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rebate_insert_approval_id` bigint NOT NULL COMMENT '新增审批id',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `acct_type_id` bigint NOT NULL COMMENT '账户分类',
  `acct_type_rule_id` bigint NOT NULL COMMENT '账户分类规则',
  `industry_type_id` bigint NOT NULL COMMENT '行业分类',
  `system_tag_id` bigint NOT NULL COMMENT '系统标签',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 52 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '返点新增审批详细信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_insert_second_approval
-- ----------------------------
DROP TABLE IF EXISTS `rebate_insert_second_approval`;
CREATE TABLE `rebate_insert_second_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `agent_id` bigint NOT NULL COMMENT '代理商id',
  `effective_type` int NULL DEFAULT NULL COMMENT '1.立即生效，2.指定时间',
  `effective_time` datetime NULL DEFAULT NULL,
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2131222128765730818 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '新增二代返点审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_insert_second_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `rebate_insert_second_approval_detail`;
CREATE TABLE `rebate_insert_second_approval_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rebate_insert_approval_id` bigint NOT NULL COMMENT '新增审批id',
  `acct_type_id` bigint NOT NULL COMMENT '账户分类',
  `acct_type_rule_id` bigint NOT NULL COMMENT '账户分类规则',
  `industry_type_id` bigint NOT NULL COMMENT '行业分类',
  `system_tag_id` bigint NOT NULL COMMENT '系统标签',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2131222137250807811 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '二代返点新增审批详细信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_recalculation_advertiser
-- ----------------------------
DROP TABLE IF EXISTS `rebate_recalculation_advertiser`;
CREATE TABLE `rebate_recalculation_advertiser`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `recalculation_id` bigint NULL DEFAULT NULL COMMENT '复算审核ID',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户ID',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `agent_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '代理商名称',
  `acct_type_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类ID',
  `acct_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类名称',
  `industry_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `industry_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业分类名称',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签ID',
  `system_tag_name` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '系统标签名称',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点复算_广告账户' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for rebate_recalculation_approval
-- ----------------------------
DROP TABLE IF EXISTS `rebate_recalculation_approval`;
CREATE TABLE `rebate_recalculation_approval`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `start_day` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '结算开始日期',
  `end_day` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '结算结束日期',
  `recalculation_type` tinyint(1) NULL DEFAULT NULL COMMENT '复算方式 1:按充值金额  2:按消耗金额',
  `business_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户类型（对公、对私 只有按消耗金额复算时才有的选）',
  `customer_reserve_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户id',
  `customer_reserve_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户名称',
  `reserve_public_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '资金结算—对公',
  `reserve_private_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '资金结算—对私',
  `account_coin_public_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '账户币结算—对公',
  `account_coin_private_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '账户币结算—对私',
  `payment_method` tinyint(1) NULL DEFAULT NULL COMMENT '结算方式 1:按资金账户  2:按账户币',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id（只有按账户币计算时才有）',
  `voucher` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '截图凭证',
  `approval_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审核编码',
  `approval_status_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '审核状态编码',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `trans_status` tinyint(1) NULL DEFAULT NULL COMMENT '2:交易中 1:成功 0:失败（账户币计算api接口场景 账户余额不足失败）',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点复算审批' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for rebate_recalculation_order
-- ----------------------------
DROP TABLE IF EXISTS `rebate_recalculation_order`;
CREATE TABLE `rebate_recalculation_order`  (
  `id` bigint NOT NULL,
  `recalculation_id` bigint NULL DEFAULT NULL COMMENT '复算审核ID',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期字符串',
  `tran_type` tinyint(1) NULL DEFAULT NULL COMMENT '交易类型（1:充值  2:退款）',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `tran_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '交易金额',
  `before_rebate_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '原返类型',
  `before_rebate_point` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '原返政策',
  `before_rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '原返金额',
  `fresh_rebate_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '新返类型',
  `fresh_rebate_point` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新返政策',
  `fresh_rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新返金额',
  `customer_reserve_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户id',
  `customer_reserve_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户名称',
  `recalculation_difference_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '复算差额',
  `difference_account_coin_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '差额账户币',
  `relation_id` bigint NULL DEFAULT NULL COMMENT '关联id （按充值金额复算时，记录对应的交易明细id）',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点复算_订单' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for rebate_recalculation_policy
-- ----------------------------
DROP TABLE IF EXISTS `rebate_recalculation_policy`;
CREATE TABLE `rebate_recalculation_policy`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `recalculation_id` bigint NULL DEFAULT NULL COMMENT '复算审核ID',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `agent_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '代理商名称',
  `acct_type_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类ID',
  `acct_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_rule_id` bigint NULL DEFAULT NULL COMMENT '账户分类规则ID',
  `acct_type_rule_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类规则名称',
  `industry_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `industry_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业分类名称',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签ID',
  `system_tag_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '系统标签名称',
  `rebate_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '返点类型',
  `public_point` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '对公政策',
  `private_point` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '对私政策',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点复算_政策' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for rebate_recalculation_trans_detail_point
-- ----------------------------
DROP TABLE IF EXISTS `rebate_recalculation_trans_detail_point`;
CREATE TABLE `rebate_recalculation_trans_detail_point`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `recalculation_id` bigint NULL DEFAULT NULL COMMENT '复算审核ID',
  `record_detail_id` bigint NULL DEFAULT NULL COMMENT '交易详情ID',
  `fresh_rebate_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '新返类型',
  `fresh_rebate_point` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新返政策',
  `fresh_rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '新返金额',
  `status` tinyint(1) NULL DEFAULT NULL COMMENT '状态 1:冻结 2:解冻（完成复算）',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '返点复算-订单明细绑定新返点' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for rebate_second_info
-- ----------------------------
DROP TABLE IF EXISTS `rebate_second_info`;
CREATE TABLE `rebate_second_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `acct_type_id` bigint NOT NULL COMMENT '账户分类id',
  `acct_type_rule_id` bigint NOT NULL COMMENT '账户分类规则id',
  `industry_type_id` bigint NOT NULL COMMENT '行业分类id',
  `system_tag_id` bigint NOT NULL COMMENT '系统标签id',
  `public_policy` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对公政策',
  `public_after` decimal(3, 1) NULL DEFAULT 0.0 COMMENT '对公后返',
  `private_policy` decimal(3, 1) NULL DEFAULT 0.0 COMMENT '对私政策',
  `private_after` decimal(3, 1) NULL DEFAULT 0.0 COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'xxxxx' COMMENT '生效状态',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除  1.正常 0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2131222154476814339 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '二代返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_type
-- ----------------------------
DROP TABLE IF EXISTS `rebate_type`;
CREATE TABLE `rebate_type`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '返点类型名',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '返点类型表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_update_approval
-- ----------------------------
DROP TABLE IF EXISTS `rebate_update_approval`;
CREATE TABLE `rebate_update_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NULL DEFAULT NULL,
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `update_num` int NOT NULL DEFAULT 0 COMMENT '更新返点数量',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '返点更新申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_update_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `rebate_update_approval_detail`;
CREATE TABLE `rebate_update_approval_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rebate_update_approval_id` bigint NOT NULL COMMENT '更新返点审批id',
  `rebate_info_id` bigint NOT NULL COMMENT '更新的返点信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_update_second_approval
-- ----------------------------
DROP TABLE IF EXISTS `rebate_update_second_approval`;
CREATE TABLE `rebate_update_second_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NULL DEFAULT NULL,
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `update_num` int NOT NULL DEFAULT 0 COMMENT '更新返点数量',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '二代返点更新申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for rebate_update_second_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `rebate_update_second_approval_detail`;
CREATE TABLE `rebate_update_second_approval_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rebate_update_approval_id` bigint NOT NULL COMMENT '更新返点审批id',
  `rebate_info_id` bigint NOT NULL COMMENT '更新的返点信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for recipient_agent
-- ----------------------------
DROP TABLE IF EXISTS `recipient_agent`;
CREATE TABLE `recipient_agent`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `recipient_id` bigint NOT NULL COMMENT '收款账户id',
  `agent_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '代理商id',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 39 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '收款账户代理商关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for recipient_content_type
-- ----------------------------
DROP TABLE IF EXISTS `recipient_content_type`;
CREATE TABLE `recipient_content_type`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '到账提醒消息类型表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for recipient_info
-- ----------------------------
DROP TABLE IF EXISTS `recipient_info`;
CREATE TABLE `recipient_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `receipt_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '收款账户全称',
  `account_type_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '账户类型',
  `bank_card_num` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '银行卡号',
  `opening_bank` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `opening_bank_num` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户行号',
  `opening_bank_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户行所属银行编码',
  `inbox` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收件邮箱',
  `corporate_id` bigint NOT NULL,
  `email_password` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '邮箱密码',
  `head_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '负责人',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `com_token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账户对应token值',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1909508476916645902 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '收款信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for recipient_info_secondary
-- ----------------------------
DROP TABLE IF EXISTS `recipient_info_secondary`;
CREATE TABLE `recipient_info_secondary`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `business_type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户类型 BUSINESS_TO_BUSINESS 对公，BUSINESS_TO_BUSINESS对私',
  `receipt_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '收款名称',
  `bank_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '银行卡账号',
  `bank_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开户行',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '二代_收款账户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for recipient_received_notification
-- ----------------------------
DROP TABLE IF EXISTS `recipient_received_notification`;
CREATE TABLE `recipient_received_notification`  (
  `id` bigint NOT NULL,
  `recipient_info_id` bigint NOT NULL,
  `message_recipient` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `message_recipient_content_type` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '到账提醒消息类型表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for red_invoice_approval
-- ----------------------------
DROP TABLE IF EXISTS `red_invoice_approval`;
CREATE TABLE `red_invoice_approval`  (
  `id` bigint NOT NULL,
  `invoice_method` tinyint UNSIGNED NOT NULL COMMENT '开票方式 1.客户开票 2.我司开票',
  `amount` decimal(13, 2) NOT NULL DEFAULT 0.00 COMMENT '开票金额',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '原因',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票客户',
  `invoice_title_id` bigint NULL DEFAULT NULL COMMENT '开票抬头记录管理id',
  `invoice_title_type` tinyint NOT NULL COMMENT '开票抬头类型 1.企业 2.个人',
  `invoice_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票主体',
  `invoice_title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票抬头',
  `tin` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '纳税人识别号',
  `bank_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户账号或银行卡号',
  `opening_bank` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `red_invoice_num` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '红票编号',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `deleted` tinyint NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '红票审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for red_invoice_blue_invoice_relation
-- ----------------------------
DROP TABLE IF EXISTS `red_invoice_blue_invoice_relation`;
CREATE TABLE `red_invoice_blue_invoice_relation`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `red_invoice_id` bigint NOT NULL COMMENT '红票id',
  `blue_invoice_id` bigint NULL DEFAULT NULL COMMENT '蓝票id',
  `deleted` int NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '红票蓝票关联信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for red_invoice_voucher
-- ----------------------------
DROP TABLE IF EXISTS `red_invoice_voucher`;
CREATE TABLE `red_invoice_voucher`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `red_invoice_id` bigint NOT NULL,
  `voucher_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '凭证url',
  `deleted` int NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '红票凭证' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for red_yellow_penalty
-- ----------------------------
DROP TABLE IF EXISTS `red_yellow_penalty`;
CREATE TABLE `red_yellow_penalty`  (
  `id` bigint NOT NULL COMMENT '主键ID',
  `account_penalty_id` bigint NOT NULL COMMENT '关联账户扣罚记录ID',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属客户ID',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '巨量广告账户ID',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户名称',
  `card_type` int NOT NULL COMMENT '红黄牌类型 1-红牌 2-黄牌 3-0.75张黄牌',
  `penalty_amount` decimal(18, 2) NOT NULL COMMENT '扣罚金额',
  `cust_reserve_acct_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '资金账户ID',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `approval_status` int NOT NULL DEFAULT 1 COMMENT '审批状态 1-审批中 2-已拒绝 3-已同意',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0-不可用 1-可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_account_penalty_id`(`account_penalty_id` ASC) USING BTREE,
  INDEX `idx_cust_id`(`cust_id` ASC) USING BTREE,
  INDEX `idx_approval_status`(`approval_status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '红黄牌扣罚记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for service_fees_settle
-- ----------------------------
DROP TABLE IF EXISTS `service_fees_settle`;
CREATE TABLE `service_fees_settle`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `settle_start_time` datetime NULL DEFAULT NULL COMMENT '结算开始时间',
  `settle_end_time` datetime NULL DEFAULT NULL COMMENT '结算结束时间',
  `calculate_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '计算方式 1 服务费，2 消耗+服务费',
  `cust_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `total_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '服务费总额',
  `customer_reserve_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '资金账户id',
  `approval_status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批状态 PENDING_APPROVAL 审批中 REJECTED_APPROVAL 已拒绝 APPROVED_APPROVAL 已同意',
  `approval_person` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批人',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `submit_person` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '提交人',
  `submit_time` datetime NULL DEFAULT NULL COMMENT '提交时间',
  `is_draft` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '0' COMMENT '是否是草稿 0 不是  1 是',
  `add_adv_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '添加类型 1 手动添加， 2 导入',
  `remark` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '服务费结算' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for settle_adv_info
-- ----------------------------
DROP TABLE IF EXISTS `settle_adv_info`;
CREATE TABLE `settle_adv_info`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `settle_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '服务费结算表id',
  `record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '记录id',
  `advertiser_id` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '广告账户id',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `settle_standard` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '结算标准 1 赠款，2非赠款，3赠款+非赠款',
  `service_fees_rate` decimal(14, 2) NULL DEFAULT NULL COMMENT '服务费点数',
  `service_fees_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '服务费金额',
  `cost_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '消耗金额',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '所属代理商',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT 'varchar',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '服务费结算广告账户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for settle_file
-- ----------------------------
DROP TABLE IF EXISTS `settle_file`;
CREATE TABLE `settle_file`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `settle_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '服务费结算表id',
  `file_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '文件地址json',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 140 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量开户开户关联文件' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for subject
-- ----------------------------
DROP TABLE IF EXISTS `subject`;
CREATE TABLE `subject`  (
  `subject_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '科目编码',
  `subject_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '科目名称',
  `subject_category` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '科目类别：asset 资产，liability 负债，common 共同，equity 所有者权益，income 收入，expense 损益-成本；引擎按 accounting_attribute 判定方向，不读本列',
  `parent_code` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '上级科目编码',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'enabled' COMMENT '状态：enabled 启用，disabled 停用',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`subject_code`) USING BTREE,
  INDEX `idx_parent`(`parent_code` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '会计科目字典' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_dept
-- ----------------------------
DROP TABLE IF EXISTS `sys_dept`;
CREATE TABLE `sys_dept`  (
  `id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `open_dept_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '第三方部门id',
  `dept_name` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '部门名称',
  `parent_dept_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '0',
  `leader_user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '负责人',
  `corporate_id` bigint NOT NULL COMMENT '关联公司',
  `order_num` int NOT NULL DEFAULT 1,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '部门表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_dict_item
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_item`;
CREATE TABLE `sys_dict_item`  (
  `dict_item_id` bigint NOT NULL AUTO_INCREMENT COMMENT '字典项ID',
  `dict_type_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '字典类型编码',
  `dict_item_name` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '字典项名称',
  `dict_item_value` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '字典项值',
  `sort` int NULL DEFAULT NULL COMMENT '排序',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '删除标志（0-未删除, 1-已删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新者',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`dict_item_id`) USING BTREE,
  INDEX `idx_dict_type_code`(`dict_type_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 206 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '字典项表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for sys_dict_type
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_type`;
CREATE TABLE `sys_dict_type`  (
  `dict_type_id` bigint NOT NULL AUTO_INCREMENT COMMENT '字典类型ID',
  `dict_type_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '字典类型名称',
  `dict_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '字典类型代码',
  `remark` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`dict_type_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 34 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '数据字典类型表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_menu`;
CREATE TABLE `sys_menu`  (
  `menu_id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `menu_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '菜单名称',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父菜单ID',
  `order_num` int NULL DEFAULT 0 COMMENT '显示顺序',
  `path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '路由地址',
  `path_key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '地址key',
  `menu_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '菜单类型（M目录 C菜单 F功能）',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '备注',
  `perms` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '权限标识',
  `data_selection` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '数据权限筛选标识 respons, createby ,all',
  `deleted` int NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT NULL COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`menu_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 674 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '菜单权限表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_modify_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_modify_log`;
CREATE TABLE `sys_modify_log`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `type` int NULL DEFAULT NULL COMMENT '类型',
  `relation_id` bigint NULL DEFAULT NULL COMMENT '关联id',
  `platform_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '营销平台',
  `before_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '修改前数据',
  `after_data` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '修改后数据',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '编辑日志' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role`  (
  `role_id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '角色名称',
  `role_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '角色权限字符串',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `role_sort` int NULL DEFAULT NULL COMMENT '显示顺序',
  `deleted` int NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`role_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 75 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '角色信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_role_dept
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_dept`;
CREATE TABLE `sys_role_dept`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `dept_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '部门ID',
  `deleted` int NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '角色和部门关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_role_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu`  (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  `data_scope` int NULL DEFAULT 0 COMMENT '数据范围（0 无权限 1：查看本人创建 2：查看本人及下级创建 3：查看全部人员创建）',
  `deleted` int NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '角色和菜单关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_role_menu_copy1
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu_copy1`;
CREATE TABLE `sys_role_menu_copy1`  (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  `data_scope` int NULL DEFAULT 0 COMMENT '数据范围（0 无权限 1：查看本人创建 2：查看本人及下级创建 3：查看全部人员创建）',
  `deleted` int NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '角色和菜单关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_role_menu_data_scope
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu_data_scope`;
CREATE TABLE `sys_role_menu_data_scope`  (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  `data_scope` int NULL DEFAULT 0 COMMENT '数据范围（0.无权限  1：查看本人创建 2：查看本人及下级创建 3：查看全部人员创建）',
  `deleted` int NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '角色和菜单关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_role_menu_data_scope_copy1
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu_data_scope_copy1`;
CREATE TABLE `sys_role_menu_data_scope_copy1`  (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  `data_scope` int NULL DEFAULT 0 COMMENT '数据范围（0.无权限  1：查看本人创建 2：查看本人及下级创建 3：查看全部人员创建）',
  `deleted` int NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '角色和菜单关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `open_user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '第三方用户id',
  `f_user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '飞书 user_id',
  `user_name` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '用户名',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `gender` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'CONFIDENTIALITY',
  `avatar` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `corporate_id` bigint NOT NULL,
  `dept_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '部门id',
  `status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'EMPLOYED' COMMENT '用户状态',
  `version` int NOT NULL DEFAULT 0,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_sys_user_corp_f_user_id`(`corporate_id` ASC, `f_user_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '用户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for sys_user_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `user_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '用户ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `deleted` int NULL DEFAULT 1 COMMENT '删除标志（1代表存在 0代表删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '创建者',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '' COMMENT '更新者',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 46 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '用户和角色关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for system_tag_info
-- ----------------------------
DROP TABLE IF EXISTS `system_tag_info`;
CREATE TABLE `system_tag_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `system_tag_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '系统标签名称',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '系统标签表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for template_leg
-- ----------------------------
DROP TABLE IF EXISTS `template_leg`;
CREATE TABLE `template_leg`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '腿ID',
  `template_id` bigint NOT NULL COMMENT '所属模板ID',
  `entry_no` int NOT NULL COMMENT '腿号，从 1 开始',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '账户类型；dynamic_account 表示运行期解析，不入字典',
  `sub_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'default' COMMENT 'clearing 子类型：general/front_rebate/claim_pending/non_business，其它填 default',
  `direction` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '借贷方向：DEBIT 借，CREDIT 贷',
  `leg_optional` tinyint NOT NULL DEFAULT 0 COMMENT '是否可选腿：0 必填，1 可选',
  `amount_rule` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'FULL' COMMENT '金额来源：FULL 业务直接给定，REMAIN 备款垫款分摊所得，RATIO/DERIVE 二期启用',
  `amount_field` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '等额校验分组名；同组腿金额必须相等，NULL 不参与等额校验',
  `ratio_field` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '比例字段，amount_rule 为 RATIO 时使用',
  `required_fields` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '必填字段，逗号分隔',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_template_entry`(`template_id` ASC, `entry_no` ASC) USING BTREE,
  INDEX `idx_account_type`(`account_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 142 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '记账模板腿' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for third_party_app_info
-- ----------------------------
DROP TABLE IF EXISTS `third_party_app_info`;
CREATE TABLE `third_party_app_info`  (
  `id` bigint NOT NULL,
  `platform_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属平台',
  `agent_id` bigint NOT NULL,
  `app_type` int NOT NULL DEFAULT 1 COMMENT '1.ad 2.千川',
  `app_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '应用名称',
  `app_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `app_secret` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `callback_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '回调地址',
  `auth_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '授权链接',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '第三方应用信息' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for trans_record
-- ----------------------------
DROP TABLE IF EXISTS `trans_record`;
CREATE TABLE `trans_record`  (
  `id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户id',
  `trans_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `target_transfer_serial` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '巨量引擎目标账户转账单号(target_transfer_serial)',
  `tran_voucher` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '交易凭证',
  `tran_capital_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转账资金类型,CREDIT_BIDDING 授信竞价 CREDIT_BRAND 授信品牌 CREDIT_GENERAL 授信通用 PREPAY_BIDDING 预付竞价 PREPAY_BRAND 预付品牌 PREPAY_GENERAL 预付通用',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点后金额',
  `truth_Amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '实付金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `tran_in_adv_id` bigint NULL DEFAULT NULL COMMENT '转入账户id',
  `tran_in_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户名称',
  `tran_out_adv_id` bigint NULL DEFAULT NULL COMMENT '转出账户id',
  `tran_out_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `deduct_fund_remark` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '扣除资金备注',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '批次号（=冻结单号），失败/终止释放新表冻结用',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID，新表账户与冻结单第一维度',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for trans_record_capital_detail
-- ----------------------------
DROP TABLE IF EXISTS `trans_record_capital_detail`;
CREATE TABLE `trans_record_capital_detail`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_capital_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转账资金类型,CREDIT_BIDDING 授信竞价 CREDIT_BRAND 授信品牌 CREDIT_GENERAL 授信通用 PREPAY_BIDDING 预付竞价 PREPAY_BRAND 预付品牌 PREPAY_GENERAL 预付通用',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `tran_in_adv_id` bigint NULL DEFAULT NULL COMMENT '转入广告账户id',
  `tran_in_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入广告账户名称',
  `tran_out_adv_id` bigint NULL DEFAULT NULL COMMENT '转出广告账户id',
  `tran_out_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出广告账户名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 转账',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '广告账户转账交易资金类型记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for trans_record_detail
-- ----------------------------
DROP TABLE IF EXISTS `trans_record_detail`;
CREATE TABLE `trans_record_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `system_tag_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '系统标签',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `industry_class_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类',
  `industry_class_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `platform_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '营销平台',
  `amount` decimal(14, 2) NOT NULL COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `trans_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `target_transfer_serial` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '巨量引擎目标账户转账单号(target_transfer_serial)',
  `tran_out_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 826 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for trans_record_ocean_detail_new_secondary
-- ----------------------------
DROP TABLE IF EXISTS `trans_record_ocean_detail_new_secondary`;
CREATE TABLE `trans_record_ocean_detail_new_secondary`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `system_tag_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '系统标签',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `industry_class_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `industry_class_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类名称',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_after_policy` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '后返政策',
  `frozen_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '冻结金额',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `agent_rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商返点',
  `agent_rebate_after_policy` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '代理商后返',
  `agent_rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商返点类型名称',
  `agent_rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商实付金额',
  `agent_profit` decimal(14, 2) NULL DEFAULT NULL COMMENT '利润',
  `tran_out_id` bigint NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` bigint NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `profit_coefficient` decimal(14, 5) NULL DEFAULT 0.00000 COMMENT '对私利润系数',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代订单详情（新）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for trans_record_ocean_detail_secondary
-- ----------------------------
DROP TABLE IF EXISTS `trans_record_ocean_detail_secondary`;
CREATE TABLE `trans_record_ocean_detail_secondary`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `system_tag_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '系统标签',
  `system_tag_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '系统标签',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `industry_class_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `industry_class_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类名称',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `tran_out_id` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代订单详情' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for trans_record_ocean_new_secondary
-- ----------------------------
DROP TABLE IF EXISTS `trans_record_ocean_new_secondary`;
CREATE TABLE `trans_record_ocean_new_secondary`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `tran_voucher` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商实付金额',
  `agent_profit` decimal(14, 2) NULL DEFAULT NULL COMMENT '利润',
  `tran_in_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户id',
  `tran_in_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户名称',
  `tran_out_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户id',
  `tran_out_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '批次号（=冻结单号），失败/终止释放新表冻结用',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID，新表账户与冻结单第一维度',
  `tran_status` int NOT NULL COMMENT '交易状态 0:待处理 1:交易成功 2:交易失败',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代订单（新）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for trans_record_ocean_secondary
-- ----------------------------
DROP TABLE IF EXISTS `trans_record_ocean_secondary`;
CREATE TABLE `trans_record_ocean_secondary`  (
  `id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `tran_voucher` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `advertiser_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易账户名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `source_type` int NULL DEFAULT 1 COMMENT '交易来源 1 自动交易，2 手动补录',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `agent_settlement_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '结算单核对的二代实结金额（元）',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代订单' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for trans_record_secondary
-- ----------------------------
DROP TABLE IF EXISTS `trans_record_secondary`;
CREATE TABLE `trans_record_secondary`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `platform_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '平台ID',
  `tran_type` tinyint(1) NULL DEFAULT NULL COMMENT '交易类型（1：充值  2：退款）',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户ID',
  `customer_reserve_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '资金账户ID',
  `account_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户ID',
  `account_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户名称',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '返点类型',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '返后金额（充值为负，退款为正）',
  `tran_voucher` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '交易凭证',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `acct_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类名称（巨量、快手）',
  `industry_class_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业分类名称（巨量、腾讯）',
  `industry_platform_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业平台名称（腾讯）',
  `system_tag_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '系统标签名称（巨量）',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `agent_settlement_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '结算单核对的二代实结金额（元）',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '二代交易记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for transaction_template
-- ----------------------------
DROP TABLE IF EXISTS `transaction_template`;
CREATE TABLE `transaction_template`  (
  `template_id` bigint NOT NULL AUTO_INCREMENT COMMENT '模板主键',
  `transaction_type` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类型（小写规范名，D-02）',
  `leg_seq` int NOT NULL COMMENT '分录腿序号',
  `leg_kind` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '腿类型 required / conditional',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户类型，22 类之一',
  `account_side` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '借贷方向 debit / credit',
  `lookup_keys` json NOT NULL COMMENT '查找键数组，如 [\"customer_id\",\"pool_type\"]；不得含平台原生标识',
  `amount_rule` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '金额规则 fixed / ratio / diff_ratio / remainder / balance',
  `amount_param` json NULL COMMENT '金额规则参数：比例值、基数引用等',
  `route_rule` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '条件腿路由：payment_inbound / customer_prepaid_first / credit_repay_first / receivable_shortfall / platform_pool_hint / partner_pool_hint / payout_mode / rebate_arrival / writeoff_target / transfer_diff',
  `route_param` json NULL COMMENT '路由参数，如 {\"when\":\"prepaid\"}；同一 route_rule 下 when 互斥的腿只展开一条',
  `reversal_of` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '反向对应哪个正向交易类型（存于反向类型的腿上）',
  `template_version` int NOT NULL DEFAULT 1 COMMENT '模板版本，写入 account_journal',
  `enabled` tinyint NOT NULL DEFAULT 1 COMMENT '1 启用 / 0 落库未启用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`template_id`) USING BTREE,
  UNIQUE INDEX `uk_template_leg`(`transaction_type` ASC, `template_version` ASC, `leg_seq` ASC) USING BTREE,
  INDEX `idx_template_reversal`(`reversal_of` ASC) USING BTREE,
  INDEX `idx_template_enabled`(`enabled` ASC, `transaction_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 441 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '分录模板' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for transaction_template_bak_20261210
-- ----------------------------
DROP TABLE IF EXISTS `transaction_template_bak_20261210`;
CREATE TABLE `transaction_template_bak_20261210`  (
  `template_id` bigint NOT NULL DEFAULT 0 COMMENT '模板主键',
  `transaction_type` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '交易类型（小写规范名，D-02）',
  `leg_seq` int NOT NULL COMMENT '分录腿序号',
  `leg_kind` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '腿类型 required / conditional',
  `account_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户类型，22 类之一',
  `account_side` varchar(8) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '借贷方向 debit / credit',
  `lookup_keys` json NOT NULL COMMENT '查找键数组，如 [\"customer_id\",\"pool_type\"]；不得含平台原生标识',
  `amount_rule` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '金额规则 fixed / ratio / diff_ratio / remainder / balance',
  `amount_param` json NULL COMMENT '金额规则参数：比例值、基数引用等',
  `route_rule` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '条件腿路由：payment_inbound / customer_prepaid_first / credit_repay_first / receivable_shortfall / platform_pool_hint / partner_pool_hint / payout_mode / rebate_arrival / writeoff_target / transfer_diff',
  `route_param` json NULL COMMENT '路由参数，如 {\"when\":\"prepaid\"}；同一 route_rule 下 when 互斥的腿只展开一条',
  `reversal_of` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '反向对应哪个正向交易类型（存于反向类型的腿上）',
  `template_version` int NOT NULL DEFAULT 1 COMMENT '模板版本，写入 account_journal',
  `enabled` tinyint NOT NULL DEFAULT 1 COMMENT '1 启用 / 0 落库未启用',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for transaction_type
-- ----------------------------
DROP TABLE IF EXISTS `transaction_type`;
CREATE TABLE `transaction_type`  (
  `transaction_type` varchar(48) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '业务类型编码',
  `type_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '业务类型名称',
  `category` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '业务分类：RECHARGE 充值，CONSUME 消耗核算，SETTLE 结算，BANK_FLOW 银行流水，WITHDRAW 提现，ADJUST 调账，ROUNDING 尾差，RISK_CONTROL 风控，ADVANCE 垫款',
  `has_journal` tinyint NOT NULL DEFAULT 1 COMMENT '是否产生分录，0 表示仅状态流转不记账',
  `need_frozen_check` tinyint NOT NULL DEFAULT 0 COMMENT '是否需校验可用余额（扣除冻结）',
  `template_branch` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '模板分叉维度：chain 按链路分模板，variant 按变体分模板，NULL 表示无分叉。取值须与 transaction_template 实际配置一致；引擎不读本列，chain/variant 由调用方显式传入',
  `status` varchar(16) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'enabled' COMMENT '状态：enabled 启用，disabled 停用',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`transaction_type`) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '业务类型字典' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for tx_account_violation_details
-- ----------------------------
DROP TABLE IF EXISTS `tx_account_violation_details`;
CREATE TABLE `tx_account_violation_details`  (
  `id` bigint NOT NULL,
  `corporate_id` int NULL DEFAULT NULL,
  `order_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '违规单id',
  `uid` bigint NOT NULL COMMENT '账户id',
  `company_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '公司名称',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `tid` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '违规 TID',
  `dcid` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '违规 DCID',
  `illegal_time` date NULL DEFAULT NULL COMMENT '违规日期',
  `new_illegal_obj` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '违规节点/对象',
  `action_type` int NULL DEFAULT NULL,
  `punish_ratio` int NULL DEFAULT NULL,
  `punish_money` int NULL DEFAULT NULL,
  `deduct_id` int NULL DEFAULT NULL,
  `deduct_money` int NULL DEFAULT NULL,
  `push_time` datetime NOT NULL COMMENT '处罚时间',
  `level` int NULL DEFAULT NULL,
  `reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `illegal_scene` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `certificate_list` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯违规账户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_acct_type_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_acct_type_info`;
CREATE TABLE `tx_acct_type_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户id',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯账户分类' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_advertiser_acct_edit_record
-- ----------------------------
DROP TABLE IF EXISTS `tx_advertiser_acct_edit_record`;
CREATE TABLE `tx_advertiser_acct_edit_record`  (
  `id` bigint NOT NULL,
  `agent_id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `edit_content` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '编辑内容',
  `edit_total` int NOT NULL DEFAULT 0 COMMENT '编辑总数',
  `status` int NOT NULL DEFAULT 1 COMMENT '任务状态 1.进行中，2已完成',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '腾讯广告账户编辑记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_advertiser_acct_edit_record_detail
-- ----------------------------
DROP TABLE IF EXISTS `tx_advertiser_acct_edit_record_detail`;
CREATE TABLE `tx_advertiser_acct_edit_record_detail`  (
  `id` bigint NOT NULL,
  `advertiser_acct_edit_record_id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '广告账户名称',
  `before_industry_class_id` bigint NULL DEFAULT NULL COMMENT '更新前行业分类',
  `before_cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新前客户ID'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯广告账户编辑记录详情表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_advertiser_acct_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_advertiser_acct_info`;
CREATE TABLE `tx_advertiser_acct_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属客户',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户名称',
  `advertiser_id` bigint NOT NULL COMMENT '账户id',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `industry_class_id` bigint NOT NULL COMMENT '行业分类id',
  `distribution_mode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '投放形式',
  `first_industry` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级分类',
  `second_industry` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级分类',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2133098961463488515 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '广告账户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_advertiser_acct_rebate_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_advertiser_acct_rebate_info`;
CREATE TABLE `tx_advertiser_acct_rebate_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `adv_acct_id` bigint NOT NULL COMMENT '广告账户记录id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户名称',
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '账户id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `distribution_mode` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '投放形式',
  `industry_class_id` bigint NULL DEFAULT NULL COMMENT '行业分类信息id',
  `industry_class_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业分类名称',
  `first_industry` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级分类',
  `second_industry` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级分类',
  `rebate_id` bigint NULL DEFAULT NULL COMMENT '返点id',
  `rebate_type_id` bigint NULL DEFAULT NULL COMMENT '返点类型',
  `rebate_type_desc` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '返点类型名称',
  `public_policy` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对公政策',
  `public_after` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对公后返',
  `private_policy` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对私后返',
  `private_after` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对私后返',
  `end_time` datetime NULL DEFAULT NULL COMMENT '返点结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（返点生效时间）',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2130899658644942850 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯广告账户返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_consume_report
-- ----------------------------
DROP TABLE IF EXISTS `tx_consume_report`;
CREATE TABLE `tx_consume_report`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总消耗',
  `cash_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '现金消耗',
  `gift_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '赠送金消耗',
  `virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '虚拟金消耗',
  `compensate_virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '补偿虚拟金消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_consume_report_2025-07
-- ----------------------------
DROP TABLE IF EXISTS `tx_consume_report_2025-07`;
CREATE TABLE `tx_consume_report_2025-07`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总消耗',
  `cash_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '现金消耗',
  `gift_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '赠送金消耗',
  `virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '虚拟金消耗',
  `compensate_virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '补偿虚拟金消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_consume_report_2025-08
-- ----------------------------
DROP TABLE IF EXISTS `tx_consume_report_2025-08`;
CREATE TABLE `tx_consume_report_2025-08`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总消耗',
  `cash_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '现金消耗',
  `gift_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '赠送金消耗',
  `virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '虚拟金消耗',
  `compensate_virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '补偿虚拟金消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_consume_report_2025-09
-- ----------------------------
DROP TABLE IF EXISTS `tx_consume_report_2025-09`;
CREATE TABLE `tx_consume_report_2025-09`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总消耗',
  `cash_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '现金消耗',
  `gift_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '赠送金消耗',
  `virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '虚拟金消耗',
  `compensate_virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '补偿虚拟金消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_consume_report_2025-11
-- ----------------------------
DROP TABLE IF EXISTS `tx_consume_report_2025-11`;
CREATE TABLE `tx_consume_report_2025-11`  (
  `id` bigint NOT NULL,
  `advertiser_id` bigint NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告账户名称',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '总消耗',
  `cash_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '现金消耗',
  `gift_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '赠送金消耗',
  `virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '虚拟金消耗',
  `compensate_virtual_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '补偿虚拟金消耗',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整json数据',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `index_advertiser_id`(`advertiser_id` ASC) USING BTREE,
  INDEX `index_date_str`(`date_str` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_illegal_complaint
-- ----------------------------
DROP TABLE IF EXISTS `tx_illegal_complaint`;
CREATE TABLE `tx_illegal_complaint`  (
  `id` bigint NOT NULL,
  `corporate_id` int NULL DEFAULT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `illegal_order_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '违规单id',
  `advertiser_account_id` bigint NOT NULL,
  `advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `action_type` int NOT NULL COMMENT '处罚动作',
  `illegal_time` datetime NOT NULL,
  `illegal_level` int NOT NULL COMMENT '违规级别',
  `illegal_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '处罚原因',
  `complaint_status` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '申述状态',
  `reject_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `reject_evidence_list` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯违规记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_industry_class_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_industry_class_info`;
CREATE TABLE `tx_industry_class_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `industry_class_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业分类名称',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2075060031925592067 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '系统标签表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_info`;
CREATE TABLE `tx_rebate_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `industry_class_id` bigint NOT NULL COMMENT '行业分类id',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'xxxxx' COMMENT '生效状态',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除  1.正常 0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2130899658493947907 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_insert_approval
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_insert_approval`;
CREATE TABLE `tx_rebate_insert_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户id',
  `effective_type` int NULL DEFAULT NULL COMMENT '1.立即生效，2.指定时间',
  `effective_time` datetime NULL DEFAULT NULL,
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2133421969906352130 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '新增返点审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_insert_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_insert_approval_detail`;
CREATE TABLE `tx_rebate_insert_approval_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rebate_insert_approval_id` bigint NOT NULL COMMENT '新增审批id',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `industry_class_id` bigint NOT NULL COMMENT '行业分类',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2133421976021647363 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '返点新增审批详细信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_insert_second_approval
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_insert_second_approval`;
CREATE TABLE `tx_rebate_insert_second_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `effective_type` int NULL DEFAULT NULL COMMENT '1.立即生效，2.指定时间',
  `effective_time` datetime NULL DEFAULT NULL,
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2075066415203344386 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '二代新增返点审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_insert_second_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_insert_second_approval_detail`;
CREATE TABLE `tx_rebate_insert_second_approval_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rebate_insert_approval_id` bigint NOT NULL COMMENT '新增审批id',
  `industry_class_id` bigint NOT NULL COMMENT '行业分类',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2075066419842244610 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '二代返点新增审批详细信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_second_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_second_info`;
CREATE TABLE `tx_rebate_second_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `industry_class_id` bigint NOT NULL COMMENT '行业分类id',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'xxxxx' COMMENT '生效状态',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除  1.正常 0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2075066968889221122 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '二代返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_update_approval
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_update_approval`;
CREATE TABLE `tx_rebate_update_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NULL DEFAULT NULL,
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2133422044606906370 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '返点更新申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_update_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_update_approval_detail`;
CREATE TABLE `tx_rebate_update_approval_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rebate_update_approval_id` bigint NOT NULL COMMENT '更新返点审批id',
  `rebate_info_id` bigint NOT NULL COMMENT '更新的返点信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2133422048532774914 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_update_second_approval
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_update_second_approval`;
CREATE TABLE `tx_rebate_update_second_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `corporate_id` bigint NULL DEFAULT NULL,
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2053022058974490626 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '二代返点更新申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_rebate_update_second_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `tx_rebate_update_second_approval_detail`;
CREATE TABLE `tx_rebate_update_second_approval_detail`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rebate_update_approval_id` bigint NOT NULL COMMENT '更新返点审批id',
  `rebate_info_id` bigint NOT NULL COMMENT '更新的返点信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2053022064859099139 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_trans_record
-- ----------------------------
DROP TABLE IF EXISTS `tx_trans_record`;
CREATE TABLE `tx_trans_record`  (
  `id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户id',
  `trans_no` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `tran_voucher` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `tran_in_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户id',
  `tran_in_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户名称',
  `tran_out_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户id',
  `tran_out_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `fund_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '资金类型 FUND_TYPE_CASH/CASH_COST/GIFT，整笔三选一',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `source_type` int NULL DEFAULT 1 COMMENT '交易来源 1 自动交易，2 手动补录',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `deduct_fund_remark` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '扣除资金备注',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '记账批次号（冻结单号/批次追溯），解析侧生成随MQ透传',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id，新表唯一键第一列',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_tx_trans_record_batch_no`(`batch_no` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '腾讯交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_trans_record_detail
-- ----------------------------
DROP TABLE IF EXISTS `tx_trans_record_detail`;
CREATE TABLE `tx_trans_record_detail`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `industry_class_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `industry_class_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类名称',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `trans_no` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `tran_out_id` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '腾讯交易记录详情表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_trans_record_detail_new_secondary
-- ----------------------------
DROP TABLE IF EXISTS `tx_trans_record_detail_new_secondary`;
CREATE TABLE `tx_trans_record_detail_new_secondary`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `industry_class_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `industry_class_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类名称',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_after_policy` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '后返政策',
  `frozen_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '冻结金额',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `agent_rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商返点',
  `agent_rebate_after_policy` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '代理商后返',
  `agent_rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商返点类型名称',
  `agent_rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商实付金额',
  `agent_profit` decimal(14, 2) NULL DEFAULT NULL COMMENT '利润',
  `tran_out_id` bigint NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` bigint NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `profit_coefficient` decimal(14, 5) NULL DEFAULT 0.00000 COMMENT '对私利润系数',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '腾讯二代交易记录详情表（新）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_trans_record_new_secondary
-- ----------------------------
DROP TABLE IF EXISTS `tx_trans_record_new_secondary`;
CREATE TABLE `tx_trans_record_new_secondary`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户id',
  `tran_voucher` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商实付金额',
  `agent_profit` decimal(14, 2) NULL DEFAULT NULL COMMENT '利润',
  `tran_in_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户id',
  `tran_in_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户名称',
  `tran_out_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户id',
  `tran_out_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 0:待处理 1:交易成功 2:交易失败',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '记账批次号（冻结单号/批次追溯），解析侧生成随MQ透传',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id，新表唯一键第一列',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_tx_secondary_batch_no`(`batch_no` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '腾讯二代交易记录表（新）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_wallet_acct_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_wallet_acct_info`;
CREATE TABLE `tx_wallet_acct_info`  (
  `id` bigint NOT NULL COMMENT 'id',
  `account_id` bigint NULL DEFAULT NULL COMMENT '账户id',
  `account_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `tx_industry_id` bigint NULL DEFAULT NULL COMMENT '广告主行业 id',
  `tx_industry_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '广告主行业',
  `associated_wallet_id` bigint NULL DEFAULT NULL COMMENT '关联钱包记录id',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯钱包账户信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_wallet_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_wallet_info`;
CREATE TABLE `tx_wallet_info`  (
  `id` bigint NOT NULL COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `wallet_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '钱包账户名称',
  `wallet_id` bigint NULL DEFAULT NULL COMMENT '钱包id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '平台代理商记录id',
  `tx_agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '腾讯代理商名',
  `bind_advertiser_cnt` int NOT NULL DEFAULT 0 COMMENT '绑定账户数量',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '腾讯钱包信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_wallet_rebate_info
-- ----------------------------
DROP TABLE IF EXISTS `tx_wallet_rebate_info`;
CREATE TABLE `tx_wallet_rebate_info`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `wallet_id` bigint NOT NULL COMMENT '钱包记录id',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'xxxxx' COMMENT '生效状态',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除  1.正常 0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_wallet_rebate_insert_approval
-- ----------------------------
DROP TABLE IF EXISTS `tx_wallet_rebate_insert_approval`;
CREATE TABLE `tx_wallet_rebate_insert_approval`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户id',
  `wallet_id` bigint NOT NULL COMMENT '所属钱包',
  `effective_type` int NULL DEFAULT NULL COMMENT '1.立即生效，2.指定时间',
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `rebate_type_id` int NOT NULL COMMENT '返点类型',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包新增返点审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_wallet_rebate_update_approval
-- ----------------------------
DROP TABLE IF EXISTS `tx_wallet_rebate_update_approval`;
CREATE TABLE `tx_wallet_rebate_update_approval`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NULL DEFAULT NULL,
  `wallet_names` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包返点更新申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_wallet_rebate_update_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `tx_wallet_rebate_update_approval_detail`;
CREATE TABLE `tx_wallet_rebate_update_approval_detail`  (
  `id` bigint NOT NULL,
  `tx_wallet_rebate_update_approval_id` bigint NOT NULL COMMENT '更新钱包返点审批id',
  `tx_wallet_rebate_info_id` bigint NOT NULL COMMENT '更新钱包的返点信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包返点更新申请详细信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_wallet_trans_record
-- ----------------------------
DROP TABLE IF EXISTS `tx_wallet_trans_record`;
CREATE TABLE `tx_wallet_trans_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'ID',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `trans_no` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `tran_voucher` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `truth_Amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '实付金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `tran_in_wallet_id` bigint NULL DEFAULT NULL COMMENT '转入钱包id',
  `tran_in_wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入钱包名称',
  `tran_out_wallet_id` bigint NULL DEFAULT NULL COMMENT '转出钱包id',
  `tran_out_wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出钱包名称',
  `biz_request_no` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '发起转账请求幂等id',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 转账',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '批次号（=冻结单号，按链接 batchId_businessType）',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID，新表账户与冻结单第一维度',
  `fund_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '发起转账单选 fund_type（腾讯钱包维度权威源）',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包转账交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for tx_wallet_trans_record_detail
-- ----------------------------
DROP TABLE IF EXISTS `tx_wallet_trans_record_detail`;
CREATE TABLE `tx_wallet_trans_record_detail`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `wallet_id` bigint NULL DEFAULT NULL COMMENT '钱包账户id',
  `wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '钱包账户名称',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商名称',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `platform_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '营销平台',
  `amount` decimal(14, 2) NOT NULL COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `trans_no` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `tran_out_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 转账',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包转账交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_material_audit_file
-- ----------------------------
DROP TABLE IF EXISTS `video_material_audit_file`;
CREATE TABLE `video_material_audit_file`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `video_name` varchar(300) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '视频文件名称',
  `poster_url` varchar(500) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '视频文件首帧地址',
  `video_id` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '视频素材id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_type_Id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `agent_name` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '代理商名称',
  `material_id` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '素材id',
  `video_url` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '视频预览url',
  `url` varchar(500) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '视频文件地址',
  `uploader` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '上传人',
  `upload_time` datetime NULL DEFAULT NULL COMMENT '上传时间',
  `upload_status_code` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '上传状态code',
  `upload_status_msg` varchar(300) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '上传状态msg',
  `video_file_url` varchar(500) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '视频文件地址',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2568 CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '视频预审文件' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_material_audit_task
-- ----------------------------
DROP TABLE IF EXISTS `video_material_audit_task`;
CREATE TABLE `video_material_audit_task`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `task_id` bigint NOT NULL COMMENT '预审任务id',
  `audit_file_id` bigint NULL DEFAULT NULL COMMENT '预审id',
  `video_name` varchar(300) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '视频文件名称',
  `poster_url` varchar(500) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '视频文件首帧地址',
  `video_id` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '视频素材id',
  `video_url` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL COMMENT '视频预览url',
  `advertiser_id` bigint NOT NULL COMMENT '账户ID',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '账户名称',
  `advertiser_subject` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '账户主体',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户类型id',
  `object_id` bigint NULL DEFAULT NULL COMMENT '审核对象id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商id',
  `audit_status` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT 'APPROVE 审核通过,REJECT 审核拒绝,AUDITING 审核中',
  `url` varchar(500) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '视频上传地址url',
  `reason_text` varchar(100) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '审核建议文案',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2568 CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '视频预审任务' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_acct_info
-- ----------------------------
DROP TABLE IF EXISTS `wallet_acct_info`;
CREATE TABLE `wallet_acct_info`  (
  `id` bigint NOT NULL COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `wallet_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '钱包账户名称',
  `wallet_id` bigint NULL DEFAULT NULL COMMENT '钱包id',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_type_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类',
  `business_lines` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '业务线',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '钱包账户表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_ocean_advertiser_relation
-- ----------------------------
DROP TABLE IF EXISTS `wallet_ocean_advertiser_relation`;
CREATE TABLE `wallet_ocean_advertiser_relation`  (
  `id` bigint NOT NULL,
  `wallet_acct_info_id` bigint NOT NULL COMMENT '钱包账户信息id',
  `ocean_advertiser_info_id` bigint NOT NULL COMMENT '巨量广告主账户信息表id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包—广告账户关联关系' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_rebate_info
-- ----------------------------
DROP TABLE IF EXISTS `wallet_rebate_info`;
CREATE TABLE `wallet_rebate_info`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `wallet_id` bigint NOT NULL COMMENT '钱包id',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'xxxxx' COMMENT '生效状态',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除  1.正常 0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_rebate_insert_approval
-- ----------------------------
DROP TABLE IF EXISTS `wallet_rebate_insert_approval`;
CREATE TABLE `wallet_rebate_insert_approval`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户id',
  `effective_type` int NULL DEFAULT NULL COMMENT '1.立即生效，2.指定时间',
  `effective_time` datetime NULL DEFAULT NULL,
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包新增返点审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_rebate_insert_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `wallet_rebate_insert_approval_detail`;
CREATE TABLE `wallet_rebate_insert_approval_detail`  (
  `id` bigint NOT NULL,
  `wallet_rebate_insert_approval_id` bigint NOT NULL COMMENT '新增审批id',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `wallet_id` bigint NOT NULL COMMENT '所属钱包',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `rebate_type_id` bigint NOT NULL COMMENT '返点类型',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包返点新增审批详细信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_rebate_update_approval
-- ----------------------------
DROP TABLE IF EXISTS `wallet_rebate_update_approval`;
CREATE TABLE `wallet_rebate_update_approval`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NULL DEFAULT NULL,
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包返点更新申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_rebate_update_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `wallet_rebate_update_approval_detail`;
CREATE TABLE `wallet_rebate_update_approval_detail`  (
  `id` bigint NOT NULL,
  `wallet_rebate_update_approval_id` bigint NOT NULL COMMENT '更新钱包返点审批id',
  `wallet_rebate_info_id` bigint NOT NULL COMMENT '更新钱包的返点信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包返点更新申请详细信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_second_acct_info
-- ----------------------------
DROP TABLE IF EXISTS `wallet_second_acct_info`;
CREATE TABLE `wallet_second_acct_info`  (
  `id` bigint NOT NULL,
  `wallet_id` bigint NULL DEFAULT NULL COMMENT '钱包id',
  `wallet_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '钱包名称',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商记录id',
  `tag` tinyint(1) NULL DEFAULT NULL COMMENT '标签（1:品牌 2:白牌）',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '逻辑删除  1.正常 0.删除',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量二代钱包' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for wallet_second_acct_type_relation
-- ----------------------------
DROP TABLE IF EXISTS `wallet_second_acct_type_relation`;
CREATE TABLE `wallet_second_acct_type_relation`  (
  `id` bigint NOT NULL,
  `wallet_id` bigint NULL DEFAULT NULL,
  `acct_type_id` int NULL DEFAULT NULL COMMENT '1. 巨量千川     2. 巨量广告    3. 巨量本地推',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '巨量二代钱包—账户类型' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for wallet_second_rebate_info
-- ----------------------------
DROP TABLE IF EXISTS `wallet_second_rebate_info`;
CREATE TABLE `wallet_second_rebate_info`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `wallet_id` bigint NOT NULL COMMENT '钱包id',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '对私后返',
  `rebate_type_id` int NOT NULL COMMENT '返点类型',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT 'xxxxx' COMMENT '生效状态',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除  1.正常 0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代钱包返点信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for wallet_second_rebate_insert_approval
-- ----------------------------
DROP TABLE IF EXISTS `wallet_second_rebate_insert_approval`;
CREATE TABLE `wallet_second_rebate_insert_approval`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NOT NULL COMMENT '公司id',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户id',
  `wallet_id` bigint NOT NULL COMMENT '所属钱包',
  `effective_type` int NULL DEFAULT NULL COMMENT '1.立即生效，2.指定时间',
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `rebate_type_id` int NOT NULL COMMENT '返点类型',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包新增返点审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_second_rebate_update_approval
-- ----------------------------
DROP TABLE IF EXISTS `wallet_second_rebate_update_approval`;
CREATE TABLE `wallet_second_rebate_update_approval`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NULL DEFAULT NULL,
  `effective_time` datetime NULL DEFAULT NULL,
  `public_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公政策',
  `public_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对公后返',
  `private_policy` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私政策',
  `private_after` decimal(5, 2) NULL DEFAULT NULL COMMENT '对私后返',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批Code,来源飞书审批',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代钱包返点更新申请' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for wallet_second_rebate_update_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `wallet_second_rebate_update_approval_detail`;
CREATE TABLE `wallet_second_rebate_update_approval_detail`  (
  `id` bigint NOT NULL,
  `wallet_rebate_update_approval_id` bigint NOT NULL COMMENT '更新钱包返点审批id',
  `wallet_rebate_info_id` bigint NOT NULL COMMENT '更新钱包的返点信息',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代钱包返点更新申请详细信息表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for wallet_second_trans_record
-- ----------------------------
DROP TABLE IF EXISTS `wallet_second_trans_record`;
CREATE TABLE `wallet_second_trans_record`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `tran_voucher` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `truth_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '实付金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `tran_wallet_id` bigint NULL DEFAULT NULL COMMENT '钱包id',
  `tran_wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '钱包名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 转账',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `source_type` int NULL DEFAULT 1 COMMENT '交易来源 1 自动交易，2 手动补录',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代钱包转账交易记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for wallet_second_trans_record_detail
-- ----------------------------
DROP TABLE IF EXISTS `wallet_second_trans_record_detail`;
CREATE TABLE `wallet_second_trans_record_detail`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `wallet_id` bigint NULL DEFAULT NULL COMMENT '钱包账户id',
  `wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '钱包账户名称',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商名称',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `platform_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '营销平台',
  `amount` decimal(14, 2) NOT NULL COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `tran_out_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 转账',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '巨量二代钱包转账交易记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for wallet_trans_record
-- ----------------------------
DROP TABLE IF EXISTS `wallet_trans_record`;
CREATE TABLE `wallet_trans_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'ID',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户id',
  `trans_no` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `tran_voucher` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `truth_Amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '实付金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `tran_in_wallet_id` bigint NULL DEFAULT NULL COMMENT '转入钱包id',
  `tran_in_wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入钱包名称',
  `tran_out_wallet_id` bigint NULL DEFAULT NULL COMMENT '转出钱包id',
  `tran_out_wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出钱包名称',
  `biz_request_no` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '发起转账请求幂等id',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 转账',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `source_type` int NULL DEFAULT 1 COMMENT '交易来源 1 自动交易，2 手动补录',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `batch_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '批次号（=冻结单号，按链接 batchId_businessType）',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID，新表账户与冻结单第一维度',
  `request_capital_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '发起转账请求侧资金明细JSON（platform+capital_type+transfer_amount+capital_sub_type），维度权威源',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包转账交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_trans_record_capital_detail
-- ----------------------------
DROP TABLE IF EXISTS `wallet_trans_record_capital_detail`;
CREATE TABLE `wallet_trans_record_capital_detail`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_capital_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转账资金类型,CREDIT_BIDDING 授信竞价 CREDIT_BRAND 授信品牌 CREDIT_GENERAL 授信通用 PREPAY_BIDDING 预付竞价 PREPAY_BRAND 预付品牌 PREPAY_GENERAL 预付通用',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `tran_in_wallet_id` bigint NULL DEFAULT NULL COMMENT '转入钱包id',
  `tran_in_wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入钱包名称',
  `tran_out_wallet_id` bigint NULL DEFAULT NULL COMMENT '转出钱包id',
  `tran_out_wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出钱包名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 转账',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包转账交易资金类型记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wallet_trans_record_detail
-- ----------------------------
DROP TABLE IF EXISTS `wallet_trans_record_detail`;
CREATE TABLE `wallet_trans_record_detail`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `wallet_id` bigint NULL DEFAULT NULL COMMENT '钱包账户id',
  `wallet_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '钱包账户名称',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商名称',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `platform_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '营销平台',
  `amount` decimal(14, 2) NOT NULL COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `trans_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `tran_out_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 转账',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '钱包转账交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wechat_xbot
-- ----------------------------
DROP TABLE IF EXISTS `wechat_xbot`;
CREATE TABLE `wechat_xbot`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `wechat_user_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '机器人企微userid',
  `wechat_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '机器人名称',
  `wechat_avatar` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '机器人企微图像',
  `name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT 'xbot名称',
  `ip` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT 'xbot ip',
  `port` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT 'xbot 端口',
  `callback_url` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '回调地址',
  `guid` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '实例id',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `client_id` int NULL DEFAULT NULL COMMENT 'xbot id',
  `deleted` int NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '微信机器人' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wechat_xbot_change_fail_record
-- ----------------------------
DROP TABLE IF EXISTS `wechat_xbot_change_fail_record`;
CREATE TABLE `wechat_xbot_change_fail_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `xbot_id` bigint NULL DEFAULT NULL COMMENT '机器人id',
  `group_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群id',
  `record_id` bigint NULL DEFAULT NULL COMMENT '记录id',
  `fail_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败类型，invite，exit',
  `deleted` int NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 20 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '微信机器人绑定成功记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wechat_xbot_change_record
-- ----------------------------
DROP TABLE IF EXISTS `wechat_xbot_change_record`;
CREATE TABLE `wechat_xbot_change_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `xbot_id` bigint NULL DEFAULT NULL COMMENT '机器人id',
  `wechat_user_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '机器人企微userid',
  `wechat_user_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '机器人企微用户名称',
  `wechat_user_avatar` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '机器人企微用户头像',
  `new_wechat_user_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '新机器人企微userid',
  `new_wechat_user_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '新机器人企微用户名',
  `new_wechat_user_avatar` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '新机器人企微用户头像',
  `name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT 'xbot name',
  `success_num` int NULL DEFAULT 0 COMMENT '更换成功',
  `fail_num` int NULL DEFAULT 0 COMMENT '更换失败',
  `exec_status` int NULL DEFAULT NULL COMMENT '执行状态 1 执行中 ，2 执行失败，3 执行成功',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 33 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '微信机器人更换记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for wechat_xbot_change_success_record
-- ----------------------------
DROP TABLE IF EXISTS `wechat_xbot_change_success_record`;
CREATE TABLE `wechat_xbot_change_success_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `xbot_id` bigint NULL DEFAULT NULL COMMENT '机器人id',
  `group_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群id',
  `record_id` bigint NULL DEFAULT NULL COMMENT '记录id',
  `deleted` int NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 49 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '微信机器人绑定成功记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xbot_info
-- ----------------------------
DROP TABLE IF EXISTS `xbot_info`;
CREATE TABLE `xbot_info`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `ip` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'ip',
  `client_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'clientId',
  `callback_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '回调地址',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `guid` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '实例id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除 0：已删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'xbot机器人配置' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_acct_type_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_acct_type_info`;
CREATE TABLE `xhs_acct_type_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '账户id',
  `virtual_seller_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '代理商vsellerId',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1948699685698400260 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书账户分类' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_advances_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_advances_approval`;
CREATE TABLE `xhs_advances_approval`  (
  `id` bigint NOT NULL,
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '申请人',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '垫款客户',
  `reserve_acct_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '备款账户',
  `advances_type` int NOT NULL,
  `amount` decimal(11, 2) NULL DEFAULT 0.00 COMMENT '垫款金额',
  `return_time_type` int NULL DEFAULT NULL COMMENT '回款时间类型',
  `return_time` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '回款时间',
  `files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '附件列表',
  `cust_liaison` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户联系人',
  `phone_number` varchar(18) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '联系电话',
  `company_name` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '主体名称',
  `collection_type` int NOT NULL DEFAULT 1 COMMENT '回款统计类型',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批编号',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `start_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT '结束时间',
  `advances_status` int NULL DEFAULT NULL COMMENT '垫款状态',
  `next_task_time` datetime NULL DEFAULT NULL COMMENT '下一次任务执行时间',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书垫款申请记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_advances_delay_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_advances_delay_approval`;
CREATE TABLE `xhs_advances_delay_approval`  (
  `id` bigint NOT NULL,
  `advances_id` bigint NOT NULL COMMENT '关联垫款申请记录id',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '申请人',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `reserve_acct_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `used_amount` decimal(11, 2) NOT NULL,
  `add_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '增加垫款金额',
  `delay_return_time` datetime NULL DEFAULT NULL COMMENT '延迟回款时间',
  `return_time` datetime NULL DEFAULT NULL COMMENT '应回款时间',
  `des` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '延迟原因',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批状态',
  `status` int NULL DEFAULT NULL COMMENT '1.生效中,2已失效',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书垫款延期申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_advances_status_record
-- ----------------------------
DROP TABLE IF EXISTS `xhs_advances_status_record`;
CREATE TABLE `xhs_advances_status_record`  (
  `id` bigint NOT NULL,
  `advances_id` bigint NOT NULL COMMENT '垫款记录id',
  `history_advances_status` int NOT NULL COMMENT '历史垫款状态',
  `new_advances_status` int NOT NULL COMMENT '新垫款状态',
  `operation_because` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '操作原因',
  `remark` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `return_time` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '应回款时间',
  `used_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '已垫款金额',
  `return_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '已回款金额',
  `not_return_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '未回款金额',
  `delay_return_time` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '延迟垫款回款时间',
  `end_time` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '规则结束时间',
  `add_advances_amount` decimal(11, 2) NULL DEFAULT NULL COMMENT '增加垫款金额',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书垫款状态变更记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_advertiser_acct_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_advertiser_acct_info`;
CREATE TABLE `xhs_advertiser_acct_info`  (
  `id` bigint NOT NULL,
  `sub_advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '子账户名称',
  `sub_advertiser_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '子账户id',
  `campaign_account_id` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '投放账号id',
  `brand_advertiser` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '品牌广告主',
  `brand_user_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `open_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `account_industry` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户行业',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '' COMMENT '邮箱',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `open_time` datetime NOT NULL COMMENT '开户时间',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `operation_type` tinyint NULL DEFAULT NULL,
  `account_label` int NULL DEFAULT NULL COMMENT '账户标签（1=现金返，2=到达返）',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT (now()),
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书广告账户信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_app_config_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_app_config_info`;
CREATE TABLE `xhs_app_config_info`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `config_type_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '账号类型',
  `callback_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '回调地址',
  `appid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'appid',
  `secret` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'secret',
  `virtual_seller_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '代理商vsellerId',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除 0：已删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书应用配置信息' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_average_point
-- ----------------------------
DROP TABLE IF EXISTS `xhs_average_point`;
CREATE TABLE `xhs_average_point`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NOT NULL,
  `data_date` date NOT NULL COMMENT '数据日期',
  `average_point` decimal(12, 2) NULL DEFAULT NULL COMMENT '每日总消耗',
  `create_time` datetime NOT NULL DEFAULT (now())
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书每日平均点位' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_balance_day_account
-- ----------------------------
DROP TABLE IF EXISTS `xhs_balance_day_account`;
CREATE TABLE `xhs_balance_day_account`  (
  `id` bigint NULL DEFAULT NULL COMMENT 'ID',
  `sub_advertiser_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账户ID',
  `sub_advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账户名称',
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '投放账户ID',
  `date_str` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `balance` decimal(10, 2) NULL DEFAULT NULL COMMENT '账户余额',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  INDEX `index_sub_advertiser_id`(`sub_advertiser_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书账户日结余' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_balance_day_account_2026-01
-- ----------------------------
DROP TABLE IF EXISTS `xhs_balance_day_account_2026-01`;
CREATE TABLE `xhs_balance_day_account_2026-01`  (
  `id` bigint NULL DEFAULT NULL COMMENT 'ID',
  `sub_advertiser_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账户ID',
  `sub_advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账户名称',
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '投放账户ID',
  `date_str` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `balance` decimal(10, 2) NULL DEFAULT NULL COMMENT '账户余额',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  INDEX `index_sub_advertiser_id`(`sub_advertiser_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书账户日结余' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_balance_day_account_2026-08
-- ----------------------------
DROP TABLE IF EXISTS `xhs_balance_day_account_2026-08`;
CREATE TABLE `xhs_balance_day_account_2026-08`  (
  `id` bigint NULL DEFAULT NULL COMMENT 'ID',
  `sub_advertiser_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账户ID',
  `sub_advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账户名称',
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '投放账户ID',
  `date_str` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `balance` decimal(10, 2) NULL DEFAULT NULL COMMENT '账户余额',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  INDEX `index_sub_advertiser_id`(`sub_advertiser_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书账户日结余' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_balance_day_account_2026-11
-- ----------------------------
DROP TABLE IF EXISTS `xhs_balance_day_account_2026-11`;
CREATE TABLE `xhs_balance_day_account_2026-11`  (
  `id` bigint NULL DEFAULT NULL COMMENT 'ID',
  `sub_advertiser_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账户ID',
  `sub_advertiser_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '子账户名称',
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '投放账户ID',
  `date_str` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `balance` decimal(10, 2) NULL DEFAULT NULL COMMENT '账户余额',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  INDEX `index_sub_advertiser_id`(`sub_advertiser_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书账户日结余' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_balance_day_agent
-- ----------------------------
DROP TABLE IF EXISTS `xhs_balance_day_agent`;
CREATE TABLE `xhs_balance_day_agent`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商ID',
  `agent_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '代理商名称',
  `date_str` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `balance` decimal(10, 2) NULL DEFAULT NULL COMMENT '账户余额',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书代理商日结余' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report`;
CREATE TABLE `xhs_consume_report`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2025-05
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2025-05`;
CREATE TABLE `xhs_consume_report_2025-05`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2025-06
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2025-06`;
CREATE TABLE `xhs_consume_report_2025-06`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2025-07
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2025-07`;
CREATE TABLE `xhs_consume_report_2025-07`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2025-08
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2025-08`;
CREATE TABLE `xhs_consume_report_2025-08`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2025-09
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2025-09`;
CREATE TABLE `xhs_consume_report_2025-09`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2025-10
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2025-10`;
CREATE TABLE `xhs_consume_report_2025-10`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2025-11
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2025-11`;
CREATE TABLE `xhs_consume_report_2025-11`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2025-12
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2025-12`;
CREATE TABLE `xhs_consume_report_2025-12`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-01
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-01`;
CREATE TABLE `xhs_consume_report_2026-01`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-02
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-02`;
CREATE TABLE `xhs_consume_report_2026-02`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-03
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-03`;
CREATE TABLE `xhs_consume_report_2026-03`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-04
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-04`;
CREATE TABLE `xhs_consume_report_2026-04`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-05
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-05`;
CREATE TABLE `xhs_consume_report_2026-05`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-06
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-06`;
CREATE TABLE `xhs_consume_report_2026-06`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-07
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-07`;
CREATE TABLE `xhs_consume_report_2026-07`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-08
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-08`;
CREATE TABLE `xhs_consume_report_2026-08`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-09
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-09`;
CREATE TABLE `xhs_consume_report_2026-09`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-10
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-10`;
CREATE TABLE `xhs_consume_report_2026-10`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-11
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-11`;
CREATE TABLE `xhs_consume_report_2026-11`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2026-12
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2026-12`;
CREATE TABLE `xhs_consume_report_2026-12`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_consume_report_2027-01
-- ----------------------------
DROP TABLE IF EXISTS `xhs_consume_report_2027-01`;
CREATE TABLE `xhs_consume_report_2027-01`  (
  `id` bigint NOT NULL,
  `date_str` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `sub_advertiser_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `sub_advertiser_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `campaign_account_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '投放账号id',
  `open_subject` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户主体',
  `brand_user_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告主用户id',
  `fee` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `corporate_id` bigint NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书消耗报表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_cust_pay_setting
-- ----------------------------
DROP TABLE IF EXISTS `xhs_cust_pay_setting`;
CREATE TABLE `xhs_cust_pay_setting`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `cust_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '客户ID',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书用户支付配置' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_group_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_group_info`;
CREATE TABLE `xhs_customer_group_info`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '客户id',
  `message_platform_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '消息平台id',
  `group_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群名称',
  `group_id` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '群id',
  `client_id` int NULL DEFAULT NULL,
  `wechat_user_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '绑定群企微用户id',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书客户群信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_info`;
CREATE TABLE `xhs_customer_info`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `cust_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户名称',
  `cust_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户类型 （字典值：CUSTOMER_TYPE）',
  `liaison` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '客户联系人',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户联系电话',
  `payment_type_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款类型（字典值：CUST_PAYMENT_TYPE）',
  `business_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '客户商务',
  `respons_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户负责人',
  `medium_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '客户媒介',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商id',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '逻辑删除 1.正常  0.删除',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书客户信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_invoice_informatio
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_invoice_informatio`;
CREATE TABLE `xhs_customer_invoice_informatio`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `invoice_title_type` int NOT NULL COMMENT '开票抬头类型 1.企业, 2个人',
  `invoice_title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票抬头',
  `invoice_title_id` bigint NULL DEFAULT NULL COMMENT '开票抬头ID（客户打款账户ID）',
  `tin` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '纳税人识别号',
  `bank_num` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '银行卡号',
  `opening_bank` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `email` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票邮箱',
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票电话',
  `address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '开票地址',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1230 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书客户开票信息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_customer_pay_acct
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_pay_acct`;
CREATE TABLE `xhs_customer_pay_acct`  (
  `id` bigint NOT NULL COMMENT '打款账户id',
  `cust_id` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL COMMENT '所属客户',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '所属备款账户',
  `business_type` varchar(30) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '打款账户类型 BUSINESS_TO_BUSINESS 对公，BUSINESS_TO_BUSINESS对私',
  `name` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '打款账户名称',
  `bank_no` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '银行卡卡号',
  `bank_name` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '开户行',
  `bank_code` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT NULL COMMENT '开户行行号',
  `deleted` tinyint(1) NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb3 COLLATE = utf8mb3_general_ci COMMENT = '小红书客户打款账户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_pay_acct_history_record
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_pay_acct_history_record`;
CREATE TABLE `xhs_customer_pay_acct_history_record`  (
  `id` bigint NOT NULL,
  `customer_pay_acct_id` bigint NOT NULL,
  `history_bank_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '历史银行卡名称',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书客户打款账户名称历史记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_pay_invoice_relation
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_pay_invoice_relation`;
CREATE TABLE `xhs_customer_pay_invoice_relation`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '打款记录ID',
  `invoice_id` bigint NULL DEFAULT NULL COMMENT '开票记录ID',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '拆分明细金额',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书打款—开票记录关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_customer_pay_record
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_pay_record`;
CREATE TABLE `xhs_customer_pay_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户id',
  `pay_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款账户名称',
  `pay_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款账户账号',
  `collect_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账户名称',
  `collect_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账号',
  `pay_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '打款金额',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属备款账户id',
  `received_time` datetime NULL DEFAULT NULL COMMENT '到账时间',
  `serial_num` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '流水号',
  `approval_status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审核状态 1 待审核，2已审核 ',
  `claim_status` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '认领状态 1 已认领，2 未认领 ',
  `record_type` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '类型 1 手动补录，2 邮件推送 ',
  `claim_time` datetime NULL DEFAULT NULL COMMENT '认领时间 ',
  `claim_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '认领人',
  `pay_screenshot` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款截图 ',
  `collect_bank_balance` decimal(14, 2) NULL DEFAULT NULL COMMENT '收款账户余额',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书客户对公打款记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_pay_red_invoice_relation
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_pay_red_invoice_relation`;
CREATE TABLE `xhs_customer_pay_red_invoice_relation`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '打款记录ID',
  `red_invoice_id` bigint NULL DEFAULT NULL COMMENT '红票记录ID',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '拆分明细金额',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书打款—红票记录关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_customer_pay_refund_relation
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_pay_refund_relation`;
CREATE TABLE `xhs_customer_pay_refund_relation`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `pay_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '打款记录ID',
  `refund_record_id` bigint NULL DEFAULT NULL COMMENT '退款记录ID',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '拆分明细金额',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书打款—退款记录关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_customer_private_pay_record
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_private_pay_record`;
CREATE TABLE `xhs_customer_private_pay_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户id',
  `pay_user_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款人名称',
  `collect_acct_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账户名称',
  `collect_acct_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账号',
  `pay_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '打款金额',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属备款账户id',
  `received_time` datetime NULL DEFAULT NULL COMMENT '到账时间',
  `claim_time` datetime NULL DEFAULT NULL COMMENT '认领时间 ',
  `claim_by` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '认领人',
  `pay_screenshot` varchar(400) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款截图 ',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书客户对私打款记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_refund_cash_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_refund_cash_approval`;
CREATE TABLE `xhs_customer_refund_cash_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '申请人',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `reserve_acct_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '备款账户id',
  `pay_account_id` bigint NULL DEFAULT NULL COMMENT '公司打款账号ID',
  `pay_bank_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '公司打款账号',
  `pay_bank_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '公司打款银行名称',
  `pay_opening_bank` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '公司打款开户行',
  `pay_opening_bank_num` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '公司打款开户行号',
  `pay_business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '打款类型',
  `recipient_account_id` bigint NULL DEFAULT NULL COMMENT '收款账户ID',
  `recipient_bank_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款银行卡号',
  `recipient_bank_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款银行名称',
  `recipient_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `recipient_business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '收款类型',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '退款金额',
  `reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '退款原因',
  `files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL,
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批code',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `red_invoice_amount` decimal(10, 2) NULL DEFAULT NULL,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1934419284382793729 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书客户退现金申请' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_reserve_acct
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_reserve_acct`;
CREATE TABLE `xhs_customer_reserve_acct`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '备款账户id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户名称',
  `reserve_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '备款金额',
  `used_advances_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '已垫款金额',
  `frozen_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '备款账户冻结金额',
  `business_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '打款账户类型 BUSINESS_TO_BUSINESS 对公，BUSINESS_TO_BUSINESS对私',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书客户备款账户' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_reserve_acct_tran_detail
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_reserve_acct_tran_detail`;
CREATE TABLE `xhs_customer_reserve_acct_tran_detail`  (
  `id` bigint NOT NULL COMMENT '交易明细id',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属备款账户id',
  `tran_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易类型 TRAN_TYPE_INIT 初始化 TRAN_TYPE_MANUAL 手动',
  `tran_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `total_amount` decimal(14, 2) NOT NULL COMMENT '备款账户即时总金额',
  `reserve_balance` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '备款余额',
  `advances_used_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '垫款已用金额',
  `reserve_modified_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '备款变更金额',
  `advances_modified_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '垫款变更金额',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '明细描述',
  `tran_no` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书客户备款账户交易明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_reserve_acct_update_record
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_reserve_acct_update_record`;
CREATE TABLE `xhs_customer_reserve_acct_update_record`  (
  `id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT 'id',
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属客户',
  `reserve_fund_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '所属资金账户id',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '金额',
  `opt_type` tinyint NULL DEFAULT NULL COMMENT '资金操作类型 1加款 2减款',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '操作原因',
  `advertiser_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `approval_status` tinyint(1) NULL DEFAULT 1 COMMENT '审批状态 1 审批中 2 已拒绝 3 已同意',
  `approval_person` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批人',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `refuse_reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '拒绝原因',
  `rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '实际金额',
  `version` int NOT NULL DEFAULT 0 COMMENT '版本号',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书资金账户金额更新记录' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_customer_reserve_update_file
-- ----------------------------
DROP TABLE IF EXISTS `xhs_customer_reserve_update_file`;
CREATE TABLE `xhs_customer_reserve_update_file`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT 'id',
  `update_record_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '更新记录id',
  `file_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件url',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书资金账户金额更新文件凭证' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_daily_consumption
-- ----------------------------
DROP TABLE IF EXISTS `xhs_daily_consumption`;
CREATE TABLE `xhs_daily_consumption`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NOT NULL,
  `data_date` date NOT NULL COMMENT '数据日期',
  `fee` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '每日总消耗',
  `create_time` datetime NOT NULL DEFAULT (now())
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书每日消耗' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_daily_consumption_subject
-- ----------------------------
DROP TABLE IF EXISTS `xhs_daily_consumption_subject`;
CREATE TABLE `xhs_daily_consumption_subject`  (
  `id` bigint NOT NULL,
  `corporate_id` bigint NOT NULL,
  `data_date` date NOT NULL COMMENT '数据时间',
  `active_subject_num` int NOT NULL DEFAULT 0 COMMENT '在投主体数',
  `daily_sales3k_active_subject_num` int NOT NULL DEFAULT 0 COMMENT '日销3k主体数',
  `daily_sales1w_active_subject_num` int NULL DEFAULT NULL,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书每日消耗主体统计表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_fail_reminder_detail_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_fail_reminder_detail_info`;
CREATE TABLE `xhs_fail_reminder_detail_info`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `reminder_id` bigint NOT NULL COMMENT '不达标提醒ID',
  `trigger_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '触发时间',
  `subject_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '主体名称',
  `cust_ids` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '所属客户列表',
  `total_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '累计消耗',
  `average_cost` decimal(10, 2) NULL DEFAULT NULL COMMENT '日均消耗',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书_不达标提醒明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_fail_reminder_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_fail_reminder_info`;
CREATE TABLE `xhs_fail_reminder_info`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `rule_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '规则名称',
  `subject_names` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '主体名称列表',
  `subject_ids` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '主体ID列表',
  `trigger_amount` decimal(10, 2) NULL DEFAULT NULL COMMENT '触发金额（单位w）',
  `reminder_time_type` tinyint(1) NULL DEFAULT NULL COMMENT '提醒时间类型（1：每月  2：第2月）',
  `reminder_days` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '提醒日期列表',
  `reminder_time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '提醒时间',
  `reminder_user_types` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '提醒人员类型（1：客户负责人  2：指定指定人员）',
  `reminder_users` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '指定提醒人员列表',
  `over_time` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '结束时间',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司ID',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书_不达标提醒' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_group_message
-- ----------------------------
DROP TABLE IF EXISTS `xhs_group_message`;
CREATE TABLE `xhs_group_message`  (
  `id` bigint NOT NULL COMMENT 'id',
  `corporate_id` int NOT NULL COMMENT '公司id',
  `group_message_type` int NOT NULL COMMENT '消息类型',
  `passphrase` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `is_open` int NOT NULL DEFAULT 1 COMMENT '是否开启 1.开启 2 关闭',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '内容',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '账户分类' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_industry_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_industry_info`;
CREATE TABLE `xhs_industry_info`  (
  `taxonomy_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '行业id',
  `taxonomy_name` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '行业名称',
  `taxonomy_level` int NOT NULL DEFAULT 0 COMMENT '行业级别',
  `parent_taxonomy_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '0' COMMENT '父级行业id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_by` varchar(31) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书行业信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_invoice_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_invoice_approval`;
CREATE TABLE `xhs_invoice_approval`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票客户',
  `invoice_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票主体',
  `invoice_type` int NOT NULL COMMENT '开票类型',
  `invoice_detail` int NULL DEFAULT NULL COMMENT '开票明细',
  `invoice_title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票抬头',
  `invoice_title_id` bigint NOT NULL DEFAULT 0 COMMENT '开票抬头id',
  `invoice_title_type` int NOT NULL COMMENT '开票抬头类型',
  `tin` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '纳税人识别号',
  `bank_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户账号或银行卡号',
  `opening_bank` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `blue_invoice_number` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '蓝票编号',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票邮箱',
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票电话',
  `address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '开票地址',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '开票金额',
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批编号',
  `apply_type` int NOT NULL DEFAULT 1 COMMENT '申请类型 1先付后开，2先开后付',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态code',
  `reamark` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备注',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1930522729467285507 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书开票申请' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_invoice_approval_invoice_file
-- ----------------------------
DROP TABLE IF EXISTS `xhs_invoice_approval_invoice_file`;
CREATE TABLE `xhs_invoice_approval_invoice_file`  (
  `id` bigint NOT NULL,
  `invoice_id` bigint NOT NULL,
  `file_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '发票下载链接',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书开票审批管理发票文件' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_invoice_approval_screenshot
-- ----------------------------
DROP TABLE IF EXISTS `xhs_invoice_approval_screenshot`;
CREATE TABLE `xhs_invoice_approval_screenshot`  (
  `id` bigint NOT NULL COMMENT 'id',
  `invoice_approval_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开票申请记录id',
  `screenshot_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '截图地址',
  `feishu_file_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '飞书文件标识码',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书开票申请记录截图' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_invoice_red
-- ----------------------------
DROP TABLE IF EXISTS `xhs_invoice_red`;
CREATE TABLE `xhs_invoice_red`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `type` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '发票类型',
  `invoice_number` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '发票号码',
  `buyer_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '购买方名称',
  `seller_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '销售方名称',
  `items` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '明细列表',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '发票金额（负数）',
  `issue_date` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '开票日期',
  `files` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '发票文件url',
  `data_json` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '完整数据json',
  `relation_id` bigint NULL DEFAULT NULL COMMENT '关联id',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '删除标识（1：未删除）',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书红字发票表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_rebate_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_info`;
CREATE TABLE `xhs_rebate_info`  (
  `id` bigint NOT NULL,
  `effective_time` datetime NOT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT ' 结束时间',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '生效状态',
  `advertiser_acct_info_id` bigint NOT NULL COMMENT '小红书广告账户id',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT ' 客户id',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `rebate_type` int NULL DEFAULT NULL COMMENT '返点类型',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公后返',
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `private_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_insert_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_insert_approval`;
CREATE TABLE `xhs_rebate_insert_approval`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `advertiser_acct_num` int NOT NULL DEFAULT 0 COMMENT '广告账户数量',
  `effective_type` int NOT NULL COMMENT '生效类型 1.立即生效 2.指定时间生效',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批code,来源飞书',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人id',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态code',
  `rebate_type` int NOT NULL,
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_after` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私后返',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书返点新增审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_insert_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_insert_approval_detail`;
CREATE TABLE `xhs_rebate_insert_approval_detail`  (
  `id` bigint NOT NULL,
  `xhs_rebate_insert_approval_id` bigint NOT NULL,
  `advertiser_acct_info_id` bigint NOT NULL COMMENT '小红书广告账户id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书返点新增审批详情表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_insert_second_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_insert_second_approval`;
CREATE TABLE `xhs_rebate_insert_second_approval`  (
  `id` bigint NOT NULL,
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `advertiser_acct_num` int NOT NULL DEFAULT 0 COMMENT '广告账户数量',
  `effective_type` int NOT NULL COMMENT '生效类型 1.立即生效 2.指定时间生效',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批code,来源飞书',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人id',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态code',
  `rebate_type` int NOT NULL,
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_after` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私后返',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书二代返点新增审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_insert_second_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_insert_second_approval_detail`;
CREATE TABLE `xhs_rebate_insert_second_approval_detail`  (
  `id` bigint NOT NULL,
  `xhs_rebate_insert_approval_id` bigint NOT NULL,
  `advertiser_acct_info_id` bigint NOT NULL COMMENT '小红书广告账户id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书二代返点新增审批详情表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_second_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_second_info`;
CREATE TABLE `xhs_rebate_second_info`  (
  `id` bigint NOT NULL,
  `effective_time` datetime NOT NULL COMMENT '生效时间',
  `end_time` datetime NULL DEFAULT NULL COMMENT ' 结束时间',
  `effective_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '生效状态',
  `advertiser_acct_info_id` bigint NOT NULL COMMENT '小红书广告账户id',
  `agent_id` bigint NOT NULL COMMENT '代理商',
  `rebate_type` int NULL DEFAULT NULL COMMENT '返点类型',
  `public_policy` decimal(3, 1) NOT NULL DEFAULT 0.0,
  `public_after` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对公后返',
  `private_policy` decimal(3, 1) NOT NULL DEFAULT 0.0 COMMENT '对私政策',
  `private_after` decimal(3, 1) NOT NULL DEFAULT 0.0,
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书二代返点信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_update_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_update_approval`;
CREATE TABLE `xhs_rebate_update_approval`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `advertiser_acct_num` int NOT NULL DEFAULT 0 COMMENT '广告账户数量',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `rebate_type` int NULL DEFAULT NULL COMMENT '返点类型',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批code,来源飞书',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人id',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态code',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_after` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私后返',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书返点更新审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_update_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_update_approval_detail`;
CREATE TABLE `xhs_rebate_update_approval_detail`  (
  `id` bigint NOT NULL,
  `xhs_rebate_update_approval_id` bigint NOT NULL,
  `rebate_info_id` bigint NOT NULL COMMENT '小红书返点信息id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书返点更新审批详情表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_update_second_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_update_second_approval`;
CREATE TABLE `xhs_rebate_update_second_approval`  (
  `id` bigint NOT NULL,
  `agent_id` bigint NOT NULL,
  `advertiser_acct_num` int NOT NULL DEFAULT 0 COMMENT '广告账户数量',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '生效时间',
  `rebate_type` int NULL DEFAULT NULL COMMENT '返点类型',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '审批code,来源飞书',
  `applicant_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '申请人id',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态code',
  `public_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对公政策',
  `private_policy` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私政策',
  `public_after` decimal(5, 2) NOT NULL DEFAULT 0.00,
  `private_after` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '对私后返',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书二代返点更新审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_rebate_update_second_approval_detail
-- ----------------------------
DROP TABLE IF EXISTS `xhs_rebate_update_second_approval_detail`;
CREATE TABLE `xhs_rebate_update_second_approval_detail`  (
  `id` bigint NOT NULL,
  `xhs_rebate_update_approval_id` bigint NOT NULL,
  `rebate_info_id` bigint NOT NULL COMMENT '小红书返点信息id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书二代返点更新审批详情表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_recipient_agent
-- ----------------------------
DROP TABLE IF EXISTS `xhs_recipient_agent`;
CREATE TABLE `xhs_recipient_agent`  (
  `id` bigint NOT NULL COMMENT 'id',
  `recipient_id` bigint NOT NULL COMMENT '收款账户id',
  `agent_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '代理商id',
  `deleted` int NOT NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1' COMMENT '更新人',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书收款账户代理商关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_recipient_info
-- ----------------------------
DROP TABLE IF EXISTS `xhs_recipient_info`;
CREATE TABLE `xhs_recipient_info`  (
  `id` bigint NOT NULL,
  `receipt_name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '收款账户全称',
  `account_type_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '账户类型',
  `bank_card_num` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '银行卡号',
  `opening_bank` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `opening_bank_num` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户行号',
  `opening_bank_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '开户行所属银行编码',
  `inbox` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收件邮箱',
  `corporate_id` bigint NOT NULL,
  `email_password` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '邮箱密码',
  `head_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '负责人',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `com_token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '收款账户对应token值',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书收款信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_red_invoice_approval
-- ----------------------------
DROP TABLE IF EXISTS `xhs_red_invoice_approval`;
CREATE TABLE `xhs_red_invoice_approval`  (
  `id` bigint NOT NULL,
  `invoice_method` tinyint UNSIGNED NOT NULL COMMENT '开票方式 1.客户开票 2.我司开票',
  `amount` decimal(13, 2) NOT NULL DEFAULT 0.00 COMMENT '开票金额',
  `reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '原因',
  `cust_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票客户',
  `invoice_title_id` bigint NULL DEFAULT NULL COMMENT '开票抬头记录管理id',
  `invoice_title_type` tinyint NOT NULL COMMENT '开票抬头类型 1.企业 2.个人',
  `invoice_subject` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票主体',
  `invoice_title` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开票抬头',
  `tin` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '纳税人识别号',
  `bank_num` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户账号或银行卡号',
  `opening_bank` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '开户行',
  `red_invoice_num` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '红票编号',
  `approval_status_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '审批状态',
  `approval_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL,
  `approval_time` datetime NULL DEFAULT NULL COMMENT '审批时间',
  `deleted` tinyint NOT NULL DEFAULT 1,
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '红票审批' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_red_invoice_blue_invoice_relation
-- ----------------------------
DROP TABLE IF EXISTS `xhs_red_invoice_blue_invoice_relation`;
CREATE TABLE `xhs_red_invoice_blue_invoice_relation`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `red_invoice_id` bigint NOT NULL COMMENT '红票id',
  `blue_invoice_id` bigint NULL DEFAULT NULL COMMENT '蓝票id',
  `deleted` int NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '红票蓝票关联信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_red_invoice_voucher
-- ----------------------------
DROP TABLE IF EXISTS `xhs_red_invoice_voucher`;
CREATE TABLE `xhs_red_invoice_voucher`  (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `red_invoice_id` bigint NOT NULL,
  `voucher_url` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '凭证url',
  `deleted` int NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '红票凭证' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_report_dark_spot_assessment
-- ----------------------------
DROP TABLE IF EXISTS `xhs_report_dark_spot_assessment`;
CREATE TABLE `xhs_report_dark_spot_assessment`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `industry_type_id` bigint NULL DEFAULT NULL COMMENT '行业分类ID',
  `industry_type_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业分类名称',
  `industry_attribute_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '行业属性名称',
  `data1` decimal(10, 2) NULL DEFAULT NULL COMMENT '双月绑定spu赛道行业竞价消耗',
  `data2` decimal(10, 2) NULL DEFAULT NULL COMMENT '双月赛道行业竞价消耗',
  `data3` decimal(10, 2) NULL DEFAULT NULL COMMENT '重点行业业绩（双月≥50万）',
  `data4` decimal(10, 2) NULL DEFAULT NULL COMMENT '其他行业业绩（双月≥30万）',
  `data5` int NULL DEFAULT NULL COMMENT '上双月且本双月总消耗均≥18万客户数',
  `data6` int NULL DEFAULT NULL COMMENT '上双月总消耗均≥18万客户数',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书报表-暗点考核' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_report_import_spu_cust
-- ----------------------------
DROP TABLE IF EXISTS `xhs_report_import_spu_cust`;
CREATE TABLE `xhs_report_import_spu_cust`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `cust_subject_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户主体名称',
  `cust_subject_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户主体ID',
  `spu_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'SPU ID',
  `spu_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT 'SPU 名称',
  `primary_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '专业号一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '专业号二级行业',
  `spu_ad_revenue` decimal(10, 2) NULL DEFAULT 0.00 COMMENT 'SPU广告流水',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书报表-单spu单客户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_report_import_total_consumption
-- ----------------------------
DROP TABLE IF EXISTS `xhs_report_import_total_consumption`;
CREATE TABLE `xhs_report_import_total_consumption`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `date_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '日期',
  `cust_subject_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户主体名称',
  `cust_subject_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '客户主体ID',
  `primary_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '一级行业',
  `second_industry` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '二级行业',
  `bid_opinions_cost` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '竞价&口碑通业绩消耗',
  `corporate_id` bigint NULL DEFAULT NULL COMMENT '公司id',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书报表-总消耗表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_report_industry
-- ----------------------------
DROP TABLE IF EXISTS `xhs_report_industry`;
CREATE TABLE `xhs_report_industry`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `type` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '类型名称',
  `industry_attribute` tinyint(1) NULL DEFAULT NULL COMMENT '行业属性（1:重点行业 2:其他行业）',
  `industry_ids` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '小红书行业分类表id（只存二级行业）',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书报表-行业分类' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_report_stock_roster
-- ----------------------------
DROP TABLE IF EXISTS `xhs_report_stock_roster`;
CREATE TABLE `xhs_report_stock_roster`  (
  `id` bigint NOT NULL DEFAULT 1 COMMENT 'ID',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '名称',
  `month_str` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '月份',
  `subject_name` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '主体名称',
  `deleted` tinyint(1) NULL DEFAULT 1 COMMENT '记录状态 0 不可用，1 可用',
  `create_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '创建人',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '更新人',
  `update_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '小红书报表-存量名单' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for xhs_trans_record
-- ----------------------------
DROP TABLE IF EXISTS `xhs_trans_record`;
CREATE TABLE `xhs_trans_record`  (
  `id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户id',
  `trans_no` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `tran_voucher` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `tran_capital_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转账资金类型,CREDIT_BIDDING 授信竞价 CREDIT_BRAND 授信品牌 CREDIT_GENERAL 授信通用 PREPAY_BIDDING 预付竞价 PREPAY_BRAND 预付品牌 PREPAY_GENERAL 预付通用',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `tran_in_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户id',
  `tran_in_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户名称',
  `tran_out_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户id',
  `tran_out_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `source_type` int NULL DEFAULT 1 COMMENT '交易来源 1 自动交易，2 手动补录',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `deduct_fund_remark` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '扣除资金备注',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_trans_record_detail
-- ----------------------------
DROP TABLE IF EXISTS `xhs_trans_record_detail`;
CREATE TABLE `xhs_trans_record_detail`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `system_tag_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '系统标签',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `industry_class_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类',
  `industry_class_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `platform_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '营销平台',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `trans_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `tran_out_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `wallet_type` tinyint(1) NULL DEFAULT NULL COMMENT '钱包类型（0：现金 1：授信）',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '1',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书交易记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_trans_record_detail_new_secondary
-- ----------------------------
DROP TABLE IF EXISTS `xhs_trans_record_detail_new_secondary`;
CREATE TABLE `xhs_trans_record_detail_new_secondary`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `advertiser_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户id',
  `advertiser_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '广告账户名称',
  `system_tag_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '系统标签',
  `system_tag_id` bigint NULL DEFAULT NULL COMMENT '系统标签',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `customer_reserve_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `industry_class_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '行业分类',
  `industry_class_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `agent_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `platform_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '营销平台',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '交易金额',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_after_policy` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '后返政策',
  `frozen_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '冻结金额',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `agent_rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商返点',
  `agent_rebate_after_policy` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '代理商后返',
  `agent_rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '代理商返点类型名称',
  `agent_rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商实付金额',
  `agent_profit` decimal(14, 2) NULL DEFAULT NULL COMMENT '利润',
  `tran_out_id` bigint NULL DEFAULT NULL COMMENT '关联充值id',
  `tran_id` bigint NULL DEFAULT NULL COMMENT '交易id',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `profit_coefficient` decimal(14, 5) NULL DEFAULT 0.00000 COMMENT '对私利润系数',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书二代交易记录详情表（新）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_trans_record_new_secondary
-- ----------------------------
DROP TABLE IF EXISTS `xhs_trans_record_new_secondary`;
CREATE TABLE `xhs_trans_record_new_secondary`  (
  `id` bigint NOT NULL,
  `cust_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '所属客户',
  `agent_id` bigint NULL DEFAULT NULL COMMENT '代理商',
  `acct_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户id',
  `tran_voucher` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易凭证',
  `tran_capital_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转账资金类型,CREDIT_BIDDING 授信竞价 CREDIT_BRAND 授信品牌 CREDIT_GENERAL 授信通用 PREPAY_BIDDING 预付竞价 PREPAY_BRAND 预付品牌 PREPAY_GENERAL 预付通用',
  `acct_type_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '账户分类名称',
  `acct_type_id` bigint NULL DEFAULT NULL COMMENT '账户分类id',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `rebate_policy` decimal(14, 2) NULL DEFAULT NULL COMMENT '返点政策',
  `rebate_type_name` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '返点类型名称',
  `rebate_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '返点后金额',
  `remain_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT '剩余金额',
  `customer_reserve_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '备款账户id',
  `agent_rebate_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '代理商实付金额',
  `agent_profit` decimal(14, 2) NULL DEFAULT NULL COMMENT '利润',
  `tran_in_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户id',
  `tran_in_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转入账户名称',
  `tran_out_adv_id` varchar(225) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户id',
  `tran_out_adv_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '转出账户名称',
  `tran_type` int NOT NULL DEFAULT 0 COMMENT '交易类型 1 充值，2 退款 3 退款',
  `tran_time` datetime NULL DEFAULT NULL COMMENT '交易时间',
  `tran_status` int NOT NULL COMMENT '交易状态 0:待处理 1:交易成功 2:交易失败',
  `reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '失败原因',
  `order_type` tinyint(1) NULL DEFAULT 1 COMMENT '订单类型 1:自动交易 2:手动补录',
  `change_reserve` tinyint(1) NULL DEFAULT NULL COMMENT '是否改变资金（1：改变  0：不改变）',
  `batch_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '批次id',
  `deleted` int NOT NULL DEFAULT 1,
  `create_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `update_by` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT '1',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书二代交易记录表（新）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for xhs_trans_record_wallet_detail
-- ----------------------------
DROP TABLE IF EXISTS `xhs_trans_record_wallet_detail`;
CREATE TABLE `xhs_trans_record_wallet_detail`  (
  `id` bigint NOT NULL COMMENT 'ID',
  `record_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '记录id',
  `trans_no` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '交易编号',
  `amount` decimal(14, 2) NULL DEFAULT NULL COMMENT '交易金额',
  `wallet_type` tinyint(1) NULL DEFAULT NULL COMMENT '钱包类型（0：现金 1：授信）',
  `tran_status` int NULL DEFAULT NULL COMMENT '交易状态 1.交易成功 2.交易失败 3.交易中 4 交易部分成功，部分失败',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '小红书资金类型交易明细' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Function structure for generate_snowflake_id
-- ----------------------------
DROP FUNCTION IF EXISTS `generate_snowflake_id`;
delimiter ;;
CREATE FUNCTION `generate_snowflake_id`()
 RETURNS bigint
  READS SQL DATA 
BEGIN
    DECLARE timestamp BIGINT;
    DECLARE machine_id BIGINT DEFAULT 1; -- 假设机器 ID 为 1
    DECLARE data_center_id BIGINT DEFAULT 0; -- 假设数据中心 ID 为 0
    DECLARE epoch BIGINT DEFAULT 1288834974657;
    -- 2010-01-01 00:00:00 UTC 的毫秒数

    -- 获取当前时间戳（毫秒）
    SET timestamp = FLOOR(UNIX_TIMESTAMP(NOW(3)) * 1000) - epoch;

    -- 检查当前时间戳
    IF timestamp = @last_timestamp THEN
        SET @sequence = (@sequence + 1) % 4096; -- 在同一毫秒内递增序列号
    ELSE
        SET @sequence = 0; -- 不同毫秒重置序列号
    END IF;

    SET @last_timestamp = timestamp;
    -- 存储当前时间戳

    -- 生成雪花 ID
    RETURN (timestamp << 22) | (data_center_id << 17) | (machine_id << 12) | @sequence;
END
;;
delimiter ;

-- ----------------------------
-- Procedure structure for sp_fix_platform_account_category
-- ----------------------------
DROP PROCEDURE IF EXISTS `sp_fix_platform_account_category`;
delimiter ;;
CREATE PROCEDURE `sp_fix_platform_account_category`(IN p_company_id BIGINT, IN p_agent_id BIGINT, IN p_category VARCHAR(32))
BEGIN
    DECLARE v_codes   INT DEFAULT 0;
    DECLARE v_code    VARCHAR(32) DEFAULT NULL;
    DECLARE v_unknown INT DEFAULT 0;
    DECLARE v_rows    INT DEFAULT 0;

    IF p_category IS NULL OR p_category = '' OR p_category = 'default'
       OR p_category NOT IN ('AD', 'QIANCHUAN', 'LOCAL', 'STAR') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: 必须传分类代码 AD / QIANCHUAN / LOCAL / STAR';
    END IF;

    -- 该代理商在业务库里的分类代码分布
    SELECT COUNT(*), COUNT(DISTINCT code), MIN(code)
      INTO v_unknown, v_codes, v_code
      FROM (
        SELECT CASE c.acct_type_class_name
                   WHEN '巨量广告'  THEN 'AD'
                   WHEN '信息流'    THEN 'AD'
                   WHEN '巨量千川'  THEN 'QIANCHUAN'
                   WHEN '巨量本地推' THEN 'LOCAL'
                   WHEN '本地推'    THEN 'LOCAL'
                   WHEN '巨量星图'  THEN 'STAR'
               END AS code
          FROM acct_type_info t
          JOIN acct_type_class_info c ON c.id = t.acct_class_type_id
         WHERE t.agent_id = p_agent_id AND t.deleted = 1
      ) x;

    IF v_unknown = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: acct_type_info 未登记该代理商的账户分类，先补业务主数据';
    END IF;

    SELECT COUNT(*) INTO v_unknown
      FROM (
        SELECT CASE c.acct_type_class_name
                   WHEN '巨量广告'  THEN 'AD'
                   WHEN '信息流'    THEN 'AD'
                   WHEN '巨量千川'  THEN 'QIANCHUAN'
                   WHEN '巨量本地推' THEN 'LOCAL'
                   WHEN '本地推'    THEN 'LOCAL'
                   WHEN '巨量星图'  THEN 'STAR'
               END AS code
          FROM acct_type_info t
          JOIN acct_type_class_info c ON c.id = t.acct_class_type_id
         WHERE t.agent_id = p_agent_id AND t.deleted = 1
      ) x
     WHERE code IS NULL;
    IF v_unknown > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: 存在未映射的账户分类名，先把该分类补进 AccountCategoryCode 枚举';
    END IF;

    IF v_codes > 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: 该代理商有多个分类 code，不能一份主数据覆盖，见脚本第 3 节';
    END IF;
    IF v_code <> p_category THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: 传入 code 与代理商实际分类不一致，先核对 acct_type_info';
    END IF;

    UPDATE platform_account
       SET account_category = p_category
     WHERE company_id = p_company_id AND agent_id = p_agent_id
       AND platform_code = 'oceanengine'
       AND platform_scope = 'account' AND wallet_type IS NULL
       AND (account_category IS NULL OR account_category = '' OR account_category = 'default');

    SET v_rows = ROW_COUNT();

    SELECT CONCAT('OK: 更新 ', v_rows, ' 行，account_category = ', p_category) AS result;
END
;;
delimiter ;

-- ----------------------------
-- Procedure structure for sp_fix_prepaid_gate
-- ----------------------------
DROP PROCEDURE IF EXISTS `sp_fix_prepaid_gate`;
delimiter ;;
CREATE PROCEDURE `sp_fix_prepaid_gate`(IN p_company_id BIGINT, IN p_cust_id BIGINT, IN p_old_id VARCHAR(50))
BEGIN
    DECLARE v_frozen     INT DEFAULT 0;
    DECLARE v_business   INT DEFAULT 0;
    DECLARE v_old_frozen INT DEFAULT 0;
    DECLARE v_used       DECIMAL(20,2) DEFAULT 0;
    DECLARE v_cust       INT DEFAULT 0;

    -- 闸门 1：不能有冻结挂在这两行上
    SELECT COUNT(*) INTO v_frozen
      FROM frozen_record f JOIN account a ON a.id = f.account_id
     WHERE a.company_id = p_company_id AND a.customer_id = p_cust_id
       AND f.status = 'frozen';
    IF v_frozen > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: 该客户仍有 frozen 状态的冻结记录，先解冻后再执行';
    END IF;

    -- 闸门 2：不能有真实业务流水（有则删账户会断链，改走「保留行」兜底）
    SELECT COUNT(*) INTO v_business
      FROM account_journal j JOIN account a ON a.id = j.account_id
     WHERE a.company_id = p_company_id AND a.customer_id = p_cust_id
       AND j.transaction_type <> 'migration_opening';
    IF v_business > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: 该客户账户已有业务流水，不能删账户行；改走脚本末尾的兜底方案';
    END IF;

    -- 闸门 3：V3 全局硬闸门
    SELECT COUNT(*) INTO v_old_frozen FROM customer_reserve_acct
     WHERE deleted = 1 AND IFNULL(frozen_amount, 0) <> 0;
    IF v_old_frozen > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: customer_reserve_acct 仍存在非零 frozen_amount，V3 会拒绝执行';
    END IF;

    -- 闸门 4：老表已用授信必须为 0（否则 V3 会多出 entry 3/4 腿）
    SELECT IFNULL(used_advances_amount, 0) INTO v_used
      FROM customer_reserve_acct WHERE id = p_old_id;
    IF v_used <> 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: 该老账户 used_advances_amount 非 0，需按 entry 3/4 口径重新核对';
    END IF;

    -- 闸门 5：客户主数据必须有效（V3 建账户行时 JOIN customer_info AND deleted = 1，
    --         缺失会静默不建行，期初流水也就全部不落库）
    SELECT COUNT(*) INTO v_cust FROM customer_info
     WHERE id = p_cust_id AND deleted = 1;
    IF v_cust = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
            'ABORT: customer_info 中不存在有效客户主数据（deleted=1），V3 不会为该客户建账户行';
    END IF;
END
;;
delimiter ;

-- ----------------------------
-- Procedure structure for sp_ledger_migrate_legacy
-- ----------------------------
DROP PROCEDURE IF EXISTS `sp_ledger_migrate_legacy`;
delimiter ;;
CREATE PROCEDURE `sp_ledger_migrate_legacy`(IN p_dry_run TINYINT, IN p_company_id BIGINT)
BEGIN
    DECLARE v_frozen      INT DEFAULT 0;
    DECLARE v_bad_pool    INT DEFAULT 0;
    DECLARE v_bad_cust    INT DEFAULT 0;
    DECLARE v_negative    INT DEFAULT 0;
    DECLARE v_scale       INT DEFAULT 0;
    DECLARE v_orphan      INT DEFAULT 0;
    DECLARE v_opening     BIGINT DEFAULT 0;
    DECLARE v_match       BIGINT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        DROP TEMPORARY TABLE IF EXISTS ledger_migration_preview;
        DROP TEMPORARY TABLE IF EXISTS ledger_migration_running;
        RESIGNAL;
    END;

    -- ---------- 1. 前置校验：任一不满足即中止（T6.1「在途冻结必须先清零，否则中止」） ----------
    SELECT COUNT(*) INTO v_frozen FROM customer_reserve_acct
     WHERE deleted = 1 AND IFNULL(frozen_amount, 0) <> 0;

    SELECT COUNT(*) INTO v_bad_pool FROM customer_reserve_acct
     WHERE deleted = 1
       AND (business_type IS NULL OR business_type NOT IN ('BUSINESS_TO_BUSINESS', 'BUSINESS_TO_CONSUMER'))
       AND (IFNULL(reserve_amount, 0) <> 0 OR IFNULL(used_advances_amount, 0) <> 0);

    SELECT COUNT(*) INTO v_bad_cust FROM customer_reserve_acct
     WHERE deleted = 1
       AND (cust_id IS NULL OR cust_id NOT REGEXP '^[1-9][0-9]*$')
       AND (IFNULL(reserve_amount, 0) <> 0 OR IFNULL(used_advances_amount, 0) <> 0);

    SELECT COUNT(*) INTO v_negative FROM customer_reserve_acct
     WHERE deleted = 1 AND (IFNULL(reserve_amount, 0) < 0 OR IFNULL(used_advances_amount, 0) < 0);

    SELECT COUNT(*) INTO v_scale FROM customer_reserve_acct
     WHERE deleted = 1 AND (reserve_amount * 100 <> TRUNCATE(reserve_amount * 100, 0)
                           OR used_advances_amount * 100 <> TRUNCATE(used_advances_amount * 100, 0));

    SELECT COUNT(*) INTO v_orphan FROM customer_reserve_acct c
     WHERE c.deleted = 1
       AND (IFNULL(c.reserve_amount, 0) <> 0 OR IFNULL(c.used_advances_amount, 0) <> 0 OR IFNULL(c.frozen_amount, 0) <> 0)
       AND NOT EXISTS (SELECT 1 FROM customer_info i WHERE i.id = c.cust_id AND i.deleted = 1);

    IF v_frozen > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: customer_reserve_acct.frozen_amount 非零，在途冻结必须先清零';
    END IF;
    IF v_bad_pool > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: business_type 为空或非对公/对私且余额非零';
    END IF;
    IF v_bad_cust > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: cust_id 为空或非数字且余额非零';
    END IF;
    IF v_orphan > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: 非零资金账户缺少有效客户主数据';
    END IF;
    IF v_negative > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: 存在负数余额，先人工核对';
    END IF;
    IF v_scale > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: 金额精度超过分（D-12 UNNECESSARY）';
    END IF;

    IF EXISTS (SELECT 1 FROM customer_reserve_acct
                WHERE deleted = 1 AND cust_id REGEXP '^[1-9][0-9]*$'
                  AND business_type IN ('BUSINESS_TO_BUSINESS', 'BUSINESS_TO_CONSUMER')
                GROUP BY cust_id, business_type HAVING COUNT(*) > 1)
       OR EXISTS (SELECT 1 FROM agent_reserve_acct WHERE deleted = 1
                  GROUP BY agent_id HAVING COUNT(*) > 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: 来源账户的目标范围重复';
    END IF;

    -- dry-run 使用会话临时表，正式迁移成功后再保存留痕。
    DROP TEMPORARY TABLE IF EXISTS ledger_migration_preview;
    CREATE TEMPORARY TABLE ledger_migration_preview (
        old_table     VARCHAR(32),
        old_id        VARCHAR(50),
        customer_id   BIGINT   NULL,
        agent_id      BIGINT   NOT NULL DEFAULT 0,
        pool_type     VARCHAR(16) NULL,
        account_type  VARCHAR(32),
        side          VARCHAR(8),
        amount        BIGINT,
        entry_no      INT,
        account_id    BIGINT   NULL,
        balance_after BIGINT   NULL,
        PRIMARY KEY (old_table, old_id, entry_no)
    );

    -- 3.1 客户备款：借 clearing_general / 贷 customer_prepaid
    INSERT INTO ledger_migration_preview (old_table, old_id, customer_id, pool_type, account_type, side, amount, entry_no)
    SELECT 'customer_reserve_acct', c.id, CAST(c.cust_id AS UNSIGNED),
           CASE c.business_type WHEN 'BUSINESS_TO_BUSINESS' THEN 'public' ELSE 'private' END,
           'clearing_general', 'debit', CAST(c.reserve_amount * 100 AS SIGNED), 1
      FROM customer_reserve_acct c
     WHERE c.deleted = 1 AND IFNULL(c.reserve_amount, 0) > 0;
    INSERT INTO ledger_migration_preview (old_table, old_id, customer_id, pool_type, account_type, side, amount, entry_no)
    SELECT 'customer_reserve_acct', c.id, CAST(c.cust_id AS UNSIGNED),
           CASE c.business_type WHEN 'BUSINESS_TO_BUSINESS' THEN 'public' ELSE 'private' END,
           'customer_prepaid', 'credit', CAST(c.reserve_amount * 100 AS SIGNED), 2
      FROM customer_reserve_acct c
     WHERE c.deleted = 1 AND IFNULL(c.reserve_amount, 0) > 0;

    -- 3.2 客户已用授信（借增科目）：借 customer_credit_used / 贷 clearing_general
    INSERT INTO ledger_migration_preview (old_table, old_id, customer_id, pool_type, account_type, side, amount, entry_no)
    SELECT 'customer_reserve_acct', c.id, CAST(c.cust_id AS UNSIGNED),
           CASE c.business_type WHEN 'BUSINESS_TO_BUSINESS' THEN 'public' ELSE 'private' END,
           'customer_credit_used', 'debit', CAST(c.used_advances_amount * 100 AS SIGNED), 3
      FROM customer_reserve_acct c
     WHERE c.deleted = 1 AND IFNULL(c.used_advances_amount, 0) > 0;
    INSERT INTO ledger_migration_preview (old_table, old_id, customer_id, pool_type, account_type, side, amount, entry_no)
    SELECT 'customer_reserve_acct', c.id, CAST(c.cust_id AS UNSIGNED),
           CASE c.business_type WHEN 'BUSINESS_TO_BUSINESS' THEN 'public' ELSE 'private' END,
           'clearing_general', 'credit', CAST(c.used_advances_amount * 100 AS SIGNED), 4
      FROM customer_reserve_acct c
     WHERE c.deleted = 1 AND IFNULL(c.used_advances_amount, 0) > 0;

    -- 3.3 代理商备款：借 partner_prepaid / 贷 clearing_general
    INSERT INTO ledger_migration_preview (old_table, old_id, agent_id, account_type, side, amount, entry_no)
    SELECT 'agent_reserve_acct', a.id, a.agent_id, 'partner_prepaid', 'debit', CAST(a.reserve_amount * 100 AS SIGNED), 1
      FROM agent_reserve_acct a
     WHERE a.deleted = 1 AND IFNULL(a.reserve_amount, 0) > 0;
    INSERT INTO ledger_migration_preview (old_table, old_id, agent_id, account_type, side, amount, entry_no)
    SELECT 'agent_reserve_acct', a.id, a.agent_id, 'clearing_general', 'credit', CAST(a.reserve_amount * 100 AS SIGNED), 2
      FROM agent_reserve_acct a
     WHERE a.deleted = 1 AND IFNULL(a.reserve_amount, 0) > 0;

    -- 汇总清算科目自己的分录净额。用第二张临时表避开 MySQL 同一语句重开临时表的限制。
    DROP TEMPORARY TABLE IF EXISTS ledger_migration_running;
    CREATE TEMPORARY TABLE ledger_migration_running AS
      SELECT old_table, old_id, entry_no,
             CASE WHEN account_type = 'clearing_general' THEN
                  SUM(CASE side WHEN 'debit' THEN amount ELSE -amount END)
                      OVER (PARTITION BY account_type ORDER BY old_table, old_id, entry_no)
                  ELSE amount END AS balance_after
        FROM ledger_migration_preview;
    UPDATE ledger_migration_preview l
      JOIN ledger_migration_running r USING (old_table, old_id, entry_no)
       SET l.balance_after = r.balance_after;
    DROP TEMPORARY TABLE ledger_migration_running;

    -- ---------- 4. 输出 ----------
    SELECT old_table, account_type, side, COUNT(*) AS legs, SUM(amount) AS total_cent
      FROM ledger_migration_preview GROUP BY old_table, account_type, side ORDER BY old_table, account_type, side;

    IF p_dry_run = 1 THEN
        SELECT l.*, a.id AS existing_account_id
          FROM ledger_migration_preview l
          LEFT JOIN account a ON a.company_id = p_company_id AND a.account_type = l.account_type
                             AND a.customer_id <=> CASE WHEN l.account_type <> 'clearing_general' THEN l.customer_id END
                             AND a.agent_id = CASE WHEN l.account_type = 'clearing_general' THEN 0 ELSE l.agent_id END
                             AND a.pool_type <=> CASE WHEN l.account_type <> 'clearing_general' THEN l.pool_type END
         ORDER BY l.old_table, l.old_id, l.entry_no;
        SELECT 'DRY-RUN 完成，未写入数据。阻断项：frozen=0 / pool=0 / cust=0 / negative=0 / scale=0 / orphan=0 均已通过' AS result;
    ELSE
        CREATE TABLE IF NOT EXISTS ledger_migration_legs LIKE ledger_migration_preview;
        START TRANSACTION;

        -- 客户两类账户按有效客户和资金池一起开户，允许零余额且不制造零金额流水。
        INSERT INTO account (company_id, account_type, owner, customer_id, pool_type, agent_id)
        SELECT DISTINCT p_company_id, t.account_type, 'customer', CAST(c.cust_id AS UNSIGNED),
               CASE c.business_type WHEN 'BUSINESS_TO_BUSINESS' THEN 'public' ELSE 'private' END, 0
          FROM customer_reserve_acct c
          JOIN customer_info i ON i.id = c.cust_id AND i.deleted = 1
          CROSS JOIN (SELECT 'customer_prepaid' AS account_type UNION ALL SELECT 'customer_credit_used') t
         WHERE c.deleted = 1 AND c.cust_id REGEXP '^[1-9][0-9]*$'
           AND c.business_type IN ('BUSINESS_TO_BUSINESS', 'BUSINESS_TO_CONSUMER')
           AND NOT EXISTS (SELECT 1 FROM account a
                            WHERE a.company_id = p_company_id AND a.account_type = t.account_type
                              AND a.customer_id = CAST(c.cust_id AS UNSIGNED) AND a.agent_id = 0
                              AND a.pool_type = CASE c.business_type WHEN 'BUSINESS_TO_BUSINESS' THEN 'public' ELSE 'private' END);

        -- ---------- 5. 建账户行（已存在则跳过） ----------
        -- 过渡科目是全局单行（agent_id = 0，无客户 / 池维度），分录腿上带的客户维度不落到账户行
        INSERT INTO account (company_id, account_type, owner, customer_id, pool_type, agent_id, balance)
        SELECT DISTINCT p_company_id, l.account_type,
               CASE l.account_type WHEN 'customer_prepaid' THEN 'customer'
                                   WHEN 'customer_credit_used' THEN 'customer'
                                   WHEN 'clearing_general' THEN 'system' ELSE 'our' END,
               CASE WHEN l.account_type = 'clearing_general' THEN NULL ELSE l.customer_id END,
               CASE WHEN l.account_type = 'clearing_general' THEN NULL ELSE l.pool_type END,
               CASE WHEN l.account_type = 'clearing_general' THEN 0 ELSE l.agent_id END, 0
          FROM ledger_migration_preview l
         WHERE NOT EXISTS (SELECT 1 FROM account a
                            WHERE a.company_id = p_company_id AND a.account_type = l.account_type
                              AND IFNULL(a.customer_id, 0) = IFNULL(CASE WHEN l.account_type = 'clearing_general' THEN NULL ELSE l.customer_id END, 0)
                              AND IFNULL(a.agent_id, 0) = CASE WHEN l.account_type = 'clearing_general' THEN 0 ELSE l.agent_id END
                              AND IFNULL(a.pool_type, '0') = IFNULL(CASE WHEN l.account_type = 'clearing_general' THEN NULL ELSE l.pool_type END, '0'));

        UPDATE ledger_migration_preview l
           JOIN account a ON a.company_id = p_company_id AND a.account_type = l.account_type
                         AND IFNULL(a.customer_id, 0) = IFNULL(CASE WHEN l.account_type = 'clearing_general' THEN NULL ELSE l.customer_id END, 0)
                         AND IFNULL(a.agent_id, 0) = CASE WHEN l.account_type = 'clearing_general' THEN 0 ELSE l.agent_id END
                         AND IFNULL(a.pool_type, '0') = IFNULL(CASE WHEN l.account_type = 'clearing_general' THEN NULL ELSE l.pool_type END, '0')
           SET l.account_id = a.id;

        -- 已有期初时只接受完全相同的重跑，防止旧余额变化后向现有账本补插断链分录。
        SELECT COUNT(*) INTO v_opening FROM account_journal
         WHERE company_id = p_company_id AND transaction_type = 'migration_opening';
        IF v_opening > 0 THEN
            SELECT COUNT(*) INTO v_match FROM ledger_migration_preview l
              JOIN account_journal j ON j.company_id = p_company_id AND j.transaction_type = 'migration_opening'
               AND j.transaction_id = CONCAT('mig:', CASE l.old_table WHEN 'customer_reserve_acct' THEN 'cra' ELSE 'ara' END, ':', l.old_id)
               AND j.entry_no = l.entry_no AND j.account_id = l.account_id AND j.balance_after = l.balance_after
               AND j.debit_amount = CASE l.side WHEN 'debit' THEN l.amount ELSE 0 END
               AND j.credit_amount = CASE l.side WHEN 'credit' THEN l.amount ELSE 0 END;
            IF v_match <> v_opening OR v_match <> (SELECT COUNT(*) FROM ledger_migration_preview) THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: 重跑预览与已存在期初流水不同';
            END IF;
        ELSEIF EXISTS (SELECT 1 FROM ledger_migration_preview l
                       JOIN account_journal j ON j.account_id = l.account_id) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'T6.1 ABORT: 期初目标账户已存在业务流水';
        END IF;

        -- ---------- 6. 写期初流水（幂等：同 transaction_id 已存在则跳过） ----------
        -- business_date / note 两列由 V1（新建库）或 V7（已建库）提供；期初流水的业务日期取迁移当天，备注写明来源
        INSERT INTO account_journal (company_id, account_id, transaction_type, transaction_id, entry_no,
                                     debit_amount, credit_amount, balance_after, customer_id, pool_type,
                                     template_version, accounting_date, accounting_period, business_date, note)
        SELECT p_company_id, l.account_id, 'migration_opening',
               CONCAT('mig:', CASE l.old_table WHEN 'customer_reserve_acct' THEN 'cra' ELSE 'ara' END, ':', l.old_id),
               l.entry_no,
               CASE l.side WHEN 'debit' THEN l.amount ELSE 0 END,
               CASE l.side WHEN 'credit' THEN l.amount ELSE 0 END,
               l.balance_after, l.customer_id, l.pool_type, 0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'),
               CURDATE(), CONCAT('期初迁移自 ', CASE l.old_table WHEN 'customer_reserve_acct' THEN 'customer_reserve_acct' ELSE 'agent_reserve_acct' END, ' #', l.old_id)
          FROM ledger_migration_preview l
         WHERE l.account_id IS NOT NULL
           AND NOT EXISTS (SELECT 1 FROM account_journal j
                            WHERE j.company_id = p_company_id AND j.transaction_type = 'migration_opening'
                              AND j.transaction_id = CONCAT('mig:', CASE l.old_table WHEN 'customer_reserve_acct' THEN 'cra' ELSE 'ara' END, ':', l.old_id)
                              AND j.entry_no = l.entry_no)
         ORDER BY l.old_table, l.old_id, l.entry_no;

        -- ---------- 7. 账户余额 = 期初流水净额（幂等：直接取净额而非累加；已有非期初流水的行不动） ----------
        -- 余额方向与引擎 BalanceDirection 一致：负债 / 收入类 贷增借减（credit − debit），资产 / 成本 / 双向类 借增贷减（debit − credit）
        UPDATE account a
           JOIN (SELECT j.account_id,
                        SUM(CASE WHEN a2.account_type IN ('customer_prepaid', 'platform_credit', 'platform_wallet_credit',
                                                         'partner_credit', 'service_income', 'partner_rebate_income',
                                                         'platform_rebate_income')
                                 THEN j.credit_amount - j.debit_amount
                                 ELSE j.debit_amount - j.credit_amount END) AS net
                   FROM account_journal j
                   JOIN account a2 ON a2.id = j.account_id
                  WHERE j.company_id = p_company_id AND j.transaction_type = 'migration_opening'
                  GROUP BY j.account_id) s ON s.account_id = a.id
           SET a.balance = s.net
         WHERE NOT EXISTS (SELECT 1 FROM account_journal x
                            WHERE x.account_id = a.id AND x.transaction_type <> 'migration_opening');

        INSERT INTO ledger_migration_legs
        SELECT l.* FROM ledger_migration_preview l
         WHERE NOT EXISTS (SELECT 1 FROM ledger_migration_legs saved
                            WHERE saved.old_table = l.old_table AND saved.old_id = l.old_id AND saved.entry_no = l.entry_no);
        COMMIT;

        SELECT account_type, COUNT(*) AS accounts, SUM(balance) AS balance_cent
          FROM account WHERE company_id = p_company_id GROUP BY account_type;
        SELECT 'MIGRATION 完成' AS result;
    END IF;

    DROP TEMPORARY TABLE ledger_migration_preview;
END
;;
delimiter ;

-- ----------------------------
-- Procedure structure for sp_migrate_one_agent_reserve_acct
-- ----------------------------
DROP PROCEDURE IF EXISTS `sp_migrate_one_agent_reserve_acct`;
delimiter ;;
CREATE PROCEDURE `sp_migrate_one_agent_reserve_acct`(IN p_company_id BIGINT, IN p_agent_id BIGINT, IN p_old_id VARCHAR(50))
BEGIN
    DECLARE v_agent_of_old   BIGINT;
    DECLARE v_old_cnt        INT DEFAULT 0;
    DECLARE v_agent_name     VARCHAR(255);
    DECLARE v_reserve        DECIMAL(20,2);
    DECLARE v_reserve_cent   BIGINT;
    DECLARE v_abs_cent       BIGINT;
    DECLARE v_agent_ok       INT DEFAULT 0;
    DECLARE v_opening        INT DEFAULT 0;
    DECLARE v_business       INT DEFAULT 0;
    DECLARE v_bad_row        INT DEFAULT 0;
    DECLARE v_prepaid_id     BIGINT;
    DECLARE v_prepaid_before BIGINT DEFAULT 0;
    DECLARE v_prepaid_after  BIGINT DEFAULT 0;
    DECLARE v_clear_id       BIGINT;
    DECLARE v_clear_before   BIGINT DEFAULT 0;
    DECLARE v_clear_after    BIGINT DEFAULT 0;

    -- ---------- 2.1 读来源并校验归属 ----------
    SELECT agent_id, IFNULL(reserve_amount, 0)
      INTO v_agent_of_old, v_reserve
      FROM agent_reserve_acct
     WHERE id = p_old_id AND deleted = 1;

    IF v_agent_of_old IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABORT: 老备款账户不存在或 deleted <> 1';
    END IF;
    IF v_agent_of_old <> p_agent_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABORT: 老表 id 与传入 agent_id 不匹配，拒绝迁移';
    END IF;

    SELECT COUNT(*) INTO v_old_cnt
      FROM agent_reserve_acct WHERE agent_id = p_agent_id AND deleted = 1;
    IF v_old_cnt > 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABORT: 该代理商存在多行有效备款账户，先人工确认哪行是真实余额';
    END IF;

    SET v_reserve_cent = CAST(v_reserve * 100 AS SIGNED);
    SET v_abs_cent     = ABS(v_reserve_cent);

    -- ---------- 2.2 代理商主数据 ----------
    SELECT COUNT(*), MAX(agent_name) INTO v_agent_ok, v_agent_name
      FROM agent_info WHERE id = p_agent_id AND deleted = 1;
    IF v_agent_ok = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABORT: agent_info 无有效代理商主数据，不建户';
    END IF;

    -- ---------- 2.3 幂等：已有期初流水则只校验不重写 ----------
    -- entry 1 的 net（借−贷）必须等于带符号的备款额，正负两种口径都能校验
    SELECT COUNT(*) INTO v_opening FROM account_journal
     WHERE company_id = p_company_id AND transaction_type = 'migration_opening'
       AND transaction_id = CONCAT('mig:ara:', p_old_id);
    IF v_opening > 0 THEN
        IF (SELECT IFNULL(SUM(debit_amount) - SUM(credit_amount), 0) FROM account_journal
             WHERE company_id = p_company_id AND transaction_type = 'migration_opening'
               AND transaction_id = CONCAT('mig:ara:', p_old_id)
               AND entry_no = 1) <> v_reserve_cent THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
                'ABORT: 已存在期初流水与本次金额不一致，需人工核对';
        END IF;
        SELECT CONCAT('SKIP: 该代理商已迁移，entry 数=', v_opening) AS result;
    ELSEIF v_abs_cent = 0 THEN
        SELECT CONCAT('SKIP: 备款为 0，无需写期初（agent_id=', p_agent_id, '）') AS result;
    ELSE
        -- ---------- 2.4 守卫：该代理商账户不能已有真实业务流水 ----------
        SELECT COUNT(*) INTO v_business
          FROM account_journal j JOIN account a ON a.id = j.account_id
         WHERE a.company_id = p_company_id AND a.agent_id = p_agent_id
           AND j.transaction_type <> 'migration_opening';
        IF v_business > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
                'ABORT: 该代理商账户已有业务流水，不能写期初，需人工核对后再迁';
        END IF;

        -- ---------- 2.5 账户行必须存在且维度正确 ----------
        SELECT COUNT(*) INTO v_bad_row FROM account
         WHERE company_id = p_company_id AND account_type = 'partner_prepaid'
           AND agent_id = p_agent_id
           AND (owner <> 'our' OR IFNULL(customer_id, 0) <> 0 OR pool_type IS NOT NULL);
        IF v_bad_row > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
                'ABORT: 现有 partner_prepaid 行的 owner/customer_id/pool_type 不符合二代备款口径';
        END IF;

        -- 已存在但余额非 0 且没有流水 = 账实不符，先停手，避免期初叠加
        SELECT COUNT(*) INTO v_bad_row FROM account
         WHERE company_id = p_company_id AND account_type = 'partner_prepaid'
           AND agent_id = p_agent_id AND IFNULL(balance, 0) <> 0;
        IF v_bad_row > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
                'ABORT: 现有 partner_prepaid 行余额非 0 且无对应流水，先人工核对再迁';
        END IF;

        INSERT INTO account (company_id, account_type, owner, customer_id, pool_type, agent_id, balance)
        SELECT p_company_id, 'partner_prepaid', 'our', NULL, NULL, p_agent_id, 0
          FROM DUAL
         WHERE NOT EXISTS (SELECT 1 FROM account a
                            WHERE a.company_id = p_company_id AND a.account_type = 'partner_prepaid'
                              AND a.agent_id = p_agent_id);

        -- 过渡科目：全局单行（agent_id = 0）
        INSERT INTO account (company_id, account_type, owner, customer_id, pool_type, agent_id, balance)
        SELECT p_company_id, 'clearing_general', 'system', NULL, NULL, 0, 0
          FROM DUAL
         WHERE NOT EXISTS (SELECT 1 FROM account a
                            WHERE a.company_id = p_company_id AND a.account_type = 'clearing_general'
                              AND a.agent_id = 0);

        SELECT id INTO v_prepaid_id FROM account
         WHERE company_id = p_company_id AND account_type = 'partner_prepaid'
           AND agent_id = p_agent_id LIMIT 1;
        SELECT id, balance INTO v_clear_id, v_clear_before FROM account
         WHERE company_id = p_company_id AND account_type = 'clearing_general' AND agent_id = 0 LIMIT 1;

        -- 停用行需恢复，否则期初记账后仍不参与台账汇总
        UPDATE account SET status = 'active'
         WHERE id = v_prepaid_id AND status <> 'active';
        UPDATE account SET status = 'active'
         WHERE id = v_clear_id AND status <> 'active';

        -- ---------- 2.6 写期初流水 + 置余额 + 写迁移腿（同一事务） ----------
        START TRANSACTION;

        SELECT balance INTO v_prepaid_before FROM account WHERE id = v_prepaid_id FOR UPDATE;
        SELECT balance INTO v_clear_before  FROM account WHERE id = v_clear_id  FOR UPDATE;

        SET v_prepaid_after = v_prepaid_before + v_reserve_cent;   -- 负备款时向下走
        SET v_clear_after   = v_clear_before   - v_reserve_cent;   -- 负备款时回头加

        IF v_reserve_cent > 0 THEN
            -- 正备款：资产类借增、过渡科目贷减
            INSERT INTO account_journal
                (company_id, account_id, transaction_type, transaction_id, entry_no,
                 debit_amount, credit_amount, balance_after, customer_id, pool_type,
                 template_version, accounting_date, accounting_period, business_date, note)
            VALUES
                (p_company_id, v_prepaid_id, 'migration_opening', CONCAT('mig:ara:', p_old_id), 1,
                 v_abs_cent, 0, v_prepaid_after, NULL, NULL,
                 0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'), CURDATE(),
                 CONCAT('期初迁移自 agent_reserve_acct #', p_old_id, '（', IFNULL(v_agent_name, ''), '）备款为正')),
                (p_company_id, v_clear_id, 'migration_opening', CONCAT('mig:ara:', p_old_id), 2,
                 0, v_abs_cent, v_clear_after, NULL, NULL,
                 0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'), CURDATE(),
                 CONCAT('期初迁移自 agent_reserve_acct #', p_old_id, '（', IFNULL(v_agent_name, ''), '）备款为正'));

            INSERT INTO ledger_migration_legs
                (old_table, old_id, customer_id, agent_id, pool_type, account_type, side, amount,
                 entry_no, account_id, balance_after)
            VALUES
                ('agent_reserve_acct', p_old_id, NULL, p_agent_id, NULL, 'partner_prepaid', 'debit',
                 v_abs_cent, 1, v_prepaid_id, v_prepaid_after),
                ('agent_reserve_acct', p_old_id, NULL, p_agent_id, NULL, 'clearing_general', 'credit',
                 v_abs_cent, 2, v_clear_id, v_clear_after);
        ELSE
            -- 负备款：资产类贷减（余额落负）、过渡科目借增，金额取绝对值
            INSERT INTO account_journal
                (company_id, account_id, transaction_type, transaction_id, entry_no,
                 debit_amount, credit_amount, balance_after, customer_id, pool_type,
                 template_version, accounting_date, accounting_period, business_date, note)
            VALUES
                (p_company_id, v_prepaid_id, 'migration_opening', CONCAT('mig:ara:', p_old_id), 1,
                 0, v_abs_cent, v_prepaid_after, NULL, NULL,
                 0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'), CURDATE(),
                 CONCAT('期初迁移自 agent_reserve_acct #', p_old_id, '（', IFNULL(v_agent_name, ''), '）备款为负')),
                (p_company_id, v_clear_id, 'migration_opening', CONCAT('mig:ara:', p_old_id), 2,
                 v_abs_cent, 0, v_clear_after, NULL, NULL,
                 0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'), CURDATE(),
                 CONCAT('期初迁移自 agent_reserve_acct #', p_old_id, '（', IFNULL(v_agent_name, ''), '）备款为负'));

            INSERT INTO ledger_migration_legs
                (old_table, old_id, customer_id, agent_id, pool_type, account_type, side, amount,
                 entry_no, account_id, balance_after)
            VALUES
                ('agent_reserve_acct', p_old_id, NULL, p_agent_id, NULL, 'partner_prepaid', 'credit',
                 v_abs_cent, 1, v_prepaid_id, v_prepaid_after),
                ('agent_reserve_acct', p_old_id, NULL, p_agent_id, NULL, 'clearing_general', 'debit',
                 v_abs_cent, 2, v_clear_id, v_clear_after);
        END IF;

        -- 余额：二代备款取老表口径（可为负），冻结清零；过渡科目按净额滚动
        UPDATE account SET balance = v_prepaid_after, frozen = 0 WHERE id = v_prepaid_id;
        UPDATE account SET balance = v_clear_after WHERE id = v_clear_id;

        COMMIT;

        SELECT CONCAT('OK: 代理商迁移完成 备款=', v_reserve_cent, '分（', IF(v_reserve_cent < 0, '负备款', '正备款'),
                      '），老表 id=', p_old_id) AS result;
    END IF;
END
;;
delimiter ;

-- ----------------------------
-- Procedure structure for sp_migrate_one_reserve_acct
-- ----------------------------
DROP PROCEDURE IF EXISTS `sp_migrate_one_reserve_acct`;
delimiter ;;
CREATE PROCEDURE `sp_migrate_one_reserve_acct`(IN p_company_id BIGINT, IN p_old_id VARCHAR(50))
BEGIN
    DECLARE v_cust_id      BIGINT;
    DECLARE v_biz          VARCHAR(32);
    DECLARE v_pool         VARCHAR(16);
    DECLARE v_reserve      DECIMAL(20,2);
    DECLARE v_used         DECIMAL(20,2);
    DECLARE v_reserve_cent BIGINT;
    DECLARE v_used_cent    BIGINT;
    DECLARE v_cust_ok      INT DEFAULT 0;
    DECLARE v_opening      INT DEFAULT 0;
    DECLARE v_business     INT DEFAULT 0;
    DECLARE v_prepaid_id   BIGINT;
    DECLARE v_credit_id    BIGINT;
    DECLARE v_clear_id     BIGINT;
    DECLARE v_clear_before BIGINT DEFAULT 0;
    DECLARE v_pool_mismatch INT DEFAULT 0;

    -- ---------- 2.1 读来源 ----------
    SELECT cust_id, business_type, IFNULL(reserve_amount, 0), IFNULL(used_advances_amount, 0)
      INTO v_cust_id, v_biz, v_reserve, v_used
      FROM customer_reserve_acct
     WHERE id = p_old_id AND deleted = 1;

    IF v_cust_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABORT: 老备款账户不存在或 deleted <> 1';
    END IF;
    IF v_biz NOT IN ('BUSINESS_TO_BUSINESS', 'BUSINESS_TO_CONSUMER') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABORT: business_type 非对公/对私，无法确定资金池';
    END IF;
    IF v_reserve < 0 OR v_used < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABORT: 老表余额为负，先人工核对';
    END IF;
    SET v_pool         = CASE v_biz WHEN 'BUSINESS_TO_BUSINESS' THEN 'public' ELSE 'private' END;
    SET v_reserve_cent = CAST(v_reserve * 100 AS SIGNED);
    SET v_used_cent    = CAST(v_used * 100 AS SIGNED);

    -- ---------- 2.2 客户主数据 ----------
    SELECT COUNT(*) INTO v_cust_ok FROM customer_info
     WHERE id = v_cust_id AND deleted = 1;
    IF v_cust_ok = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ABORT: customer_info 无有效客户主数据，不建户';
    END IF;

    -- ---------- 2.3 幂等：已有期初流水则只校验不重写 ----------
    SELECT COUNT(*) INTO v_opening FROM account_journal
     WHERE company_id = p_company_id AND transaction_type = 'migration_opening'
       AND transaction_id = CONCAT('mig:cra:', p_old_id);
    IF v_opening > 0 THEN
        IF (SELECT IFNULL(SUM(credit_amount), 0) FROM account_journal
             WHERE company_id = p_company_id AND transaction_type = 'migration_opening'
               AND transaction_id = CONCAT('mig:cra:', p_old_id)
               AND entry_no = 2) <> v_reserve_cent THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
                'ABORT: 已存在期初流水与本次金额不一致，需人工核对';
        END IF;
        SELECT CONCAT('SKIP: 该账户已迁移，entry 数=', v_opening) AS result;
    ELSE
        -- ---------- 2.4 守卫：该客户账户不能已有真实业务流水 ----------
        SELECT COUNT(*) INTO v_business
          FROM account_journal j JOIN account a ON a.id = j.account_id
         WHERE a.company_id = p_company_id AND a.customer_id = v_cust_id
           AND j.transaction_type <> 'migration_opening';
        IF v_business > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
                'ABORT: 该客户账户已有业务流水，不能写期初，需人工核对后再迁';
        END IF;

        -- ---------- 2.5 账户行必须存在且资金池一致 ----------
        SELECT COUNT(*) INTO v_pool_mismatch FROM account
         WHERE company_id = p_company_id AND customer_id = v_cust_id AND agent_id = 0
           AND account_type IN ('customer_prepaid', 'customer_credit_used')
           AND IFNULL(pool_type, '0') <> v_pool;
        IF v_pool_mismatch > 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT =
                'ABORT: 现有客户账户行的 pool_type 与老表 business_type 不一致，先人工核对';
        END IF;

        INSERT INTO account (company_id, account_type, owner, customer_id, pool_type, agent_id, balance)
        SELECT p_company_id, t.account_type, 'customer', v_cust_id, v_pool, 0, 0
          FROM (SELECT 'customer_prepaid' AS account_type UNION ALL SELECT 'customer_credit_used') t
         WHERE NOT EXISTS (SELECT 1 FROM account a
                            WHERE a.company_id = p_company_id AND a.account_type = t.account_type
                              AND a.customer_id = v_cust_id AND a.agent_id = 0
                              AND a.pool_type = v_pool);

        -- 过渡科目：全局单行
        INSERT INTO account (company_id, account_type, owner, customer_id, pool_type, agent_id, balance)
        SELECT p_company_id, 'clearing_general', 'system', NULL, NULL, 0, 0
          FROM DUAL
         WHERE NOT EXISTS (SELECT 1 FROM account a
                            WHERE a.company_id = p_company_id AND a.account_type = 'clearing_general'
                              AND a.agent_id = 0);

        SELECT id INTO v_prepaid_id FROM account
         WHERE company_id = p_company_id AND account_type = 'customer_prepaid'
           AND customer_id = v_cust_id AND agent_id = 0 AND pool_type = v_pool LIMIT 1;
        SELECT id INTO v_credit_id FROM account
         WHERE company_id = p_company_id AND account_type = 'customer_credit_used'
           AND customer_id = v_cust_id AND agent_id = 0 AND pool_type = v_pool LIMIT 1;
        SELECT id, balance INTO v_clear_id, v_clear_before FROM account
         WHERE company_id = p_company_id AND account_type = 'clearing_general' AND agent_id = 0 LIMIT 1;

        -- ---------- 2.6 写期初流水 + 置余额 + 写迁移腿（同一事务） ----------
        START TRANSACTION;

        -- 事务内重读过渡科目余额并加锁，保证 balance_after 与最终余额一致
        SELECT balance INTO v_clear_before FROM account WHERE id = v_clear_id FOR UPDATE;

        INSERT INTO account_journal
            (company_id, account_id, transaction_type, transaction_id, entry_no,
             debit_amount, credit_amount, balance_after, customer_id, pool_type,
             template_version, accounting_date, accounting_period, business_date, note)
        VALUES
            (p_company_id, v_clear_id, 'migration_opening', CONCAT('mig:cra:', p_old_id), 1,
             v_reserve_cent, 0, v_clear_before + v_reserve_cent, NULL, NULL,
             0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'), CURDATE(),
             CONCAT('期初迁移自 customer_reserve_acct #', p_old_id)),
            (p_company_id, v_prepaid_id, 'migration_opening', CONCAT('mig:cra:', p_old_id), 2,
             0, v_reserve_cent, v_reserve_cent, v_cust_id, v_pool,
             0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'), CURDATE(),
             CONCAT('期初迁移自 customer_reserve_acct #', p_old_id));

        IF v_used_cent > 0 THEN
            INSERT INTO account_journal
                (company_id, account_id, transaction_type, transaction_id, entry_no,
                 debit_amount, credit_amount, balance_after, customer_id, pool_type,
                 template_version, accounting_date, accounting_period, business_date, note)
            VALUES
                (p_company_id, v_credit_id, 'migration_opening', CONCAT('mig:cra:', p_old_id), 3,
                 v_used_cent, 0, v_used_cent, v_cust_id, v_pool,
                 0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'), CURDATE(),
                 CONCAT('期初迁移自 customer_reserve_acct #', p_old_id)),
                (p_company_id, v_clear_id, 'migration_opening', CONCAT('mig:cra:', p_old_id), 4,
                 0, v_used_cent, v_clear_before + v_reserve_cent - v_used_cent, NULL, NULL,
                 0, CURDATE(), DATE_FORMAT(CURDATE(), '%Y-%m'), CURDATE(),
                 CONCAT('期初迁移自 customer_reserve_acct #', p_old_id));
        END IF;

        -- 余额：客户侧取老表口径，冻结清零；过渡科目按净额滚动
        UPDATE account SET balance = v_reserve_cent, frozen = 0
         WHERE id = v_prepaid_id;
        UPDATE account SET balance = v_used_cent, frozen = 0
         WHERE id = v_credit_id;
        UPDATE account SET balance = v_clear_before + v_reserve_cent - v_used_cent
         WHERE id = v_clear_id;

        -- 迁移腿留痕（与 V3 同结构）
        INSERT INTO ledger_migration_legs
            (old_table, old_id, customer_id, agent_id, pool_type, account_type, side, amount,
             entry_no, account_id, balance_after)
        VALUES
            ('customer_reserve_acct', p_old_id, v_cust_id, 0, v_pool, 'clearing_general', 'debit',
             v_reserve_cent, 1, v_clear_id, v_clear_before + v_reserve_cent),
            ('customer_reserve_acct', p_old_id, v_cust_id, 0, v_pool, 'customer_prepaid', 'credit',
             v_reserve_cent, 2, v_prepaid_id, v_reserve_cent);

        IF v_used_cent > 0 THEN
            INSERT INTO ledger_migration_legs
                (old_table, old_id, customer_id, agent_id, pool_type, account_type, side, amount,
                 entry_no, account_id, balance_after)
            VALUES
                ('customer_reserve_acct', p_old_id, v_cust_id, 0, v_pool, 'customer_credit_used', 'debit',
                 v_used_cent, 3, v_credit_id, v_used_cent),
                ('customer_reserve_acct', p_old_id, v_cust_id, 0, v_pool, 'clearing_general', 'credit',
                 v_used_cent, 4, v_clear_id, v_clear_before + v_reserve_cent - v_used_cent);
        END IF;

        COMMIT;

        SELECT CONCAT('OK: 迁移完成 备款=', v_reserve_cent, '分 已用授信=', v_used_cent, '分') AS result;
    END IF;
END
;;
delimiter ;

-- ----------------------------
-- Procedure structure for sp_ocean_assert_no_legacy_blocked
-- ----------------------------
DROP PROCEDURE IF EXISTS `sp_ocean_assert_no_legacy_blocked`;
delimiter ;;
CREATE PROCEDURE `sp_ocean_assert_no_legacy_blocked`()
BEGIN
    IF EXISTS (SELECT 1 FROM tmp_ocean_legacy_blocked) THEN
        SELECT '下列旧 default 平台账户仍有流水/冻结/调账/余额，且无法唯一判定分类，请人工处理后重跑本脚本' AS warning;
        SELECT * FROM tmp_ocean_legacy_blocked ORDER BY agent_id, fund_type;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ABORT: 巨量一代仍有无法归类的旧 default 平台账户，见上一条结果集';
    END IF;
END
;;
delimiter ;

-- ----------------------------
-- Procedure structure for sp_ocean_assert_v34
-- ----------------------------
DROP PROCEDURE IF EXISTS `sp_ocean_assert_v34`;
delimiter ;;
CREATE PROCEDURE `sp_ocean_assert_v34`()
BEGIN
    IF (SELECT COUNT(*)
          FROM information_schema.STATISTICS
         WHERE TABLE_SCHEMA = DATABASE()
           AND TABLE_NAME = 'platform_account'
           AND INDEX_NAME = 'uk_platform_account') <> 5 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ABORT: uk_platform_account 非 V34 五列唯一键，请先执行 V34__platform_account_category.sql';
    END IF;
END
;;
delimiter ;

-- ----------------------------
-- Triggers structure for table account_journal
-- ----------------------------
DROP TRIGGER IF EXISTS `trg_journal_no_update`;
delimiter ;;
CREATE TRIGGER `trg_journal_no_update` BEFORE UPDATE ON `account_journal` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INV-7: account_journal is append-only, use reversal posting'
;;
delimiter ;

-- ----------------------------
-- Triggers structure for table account_journal
-- ----------------------------
DROP TRIGGER IF EXISTS `trg_journal_no_delete`;
delimiter ;;
CREATE TRIGGER `trg_journal_no_delete` BEFORE DELETE ON `account_journal` FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'INV-7: account_journal is append-only, use reversal posting'
;;
delimiter ;

SET FOREIGN_KEY_CHECKS = 1;
