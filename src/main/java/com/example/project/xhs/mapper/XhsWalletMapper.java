package com.example.project.xhs.mapper;

import com.example.project.xhs.model.entity.XhsWalletRows.Account;
import com.example.project.xhs.model.entity.XhsWalletRows.Balance;
import com.example.project.xhs.model.entity.XhsWalletRows.LedgerEntry;
import com.example.project.xhs.model.entity.XhsWalletRows.SellerBalance;
import com.example.project.xhs.model.entity.XhsWalletRows.Wallet;
import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
@Profile("mysql")
public class XhsWalletMapper {
    private final JdbcClient jdbc;

    /** 使用 JDBC 客户端访问钱包相关表。 */
    public XhsWalletMapper(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    /** 按用户 ID 查询主账户并锁定该账户行。 */
    public Optional<Account> lockAccount(String userId) {
        return jdbc.sql("SELECT id, status FROM xhs_account WHERE user_id = :userId FOR UPDATE")
                .param("userId", userId)
                .query((rs, row) -> new Account(rs.getLong("id"), rs.getInt("status"))).optional();
    }

    /** 按虚拟卖家 ID 查询钱包及其所属账户的状态。 */
    public Optional<Wallet> findWallet(String sellerId) {
        return jdbc.sql("""
                SELECT w.id, w.account_id, w.status, a.status AS account_status
                FROM xhs_account a JOIN xhs_wallet w ON w.account_id = a.id
                WHERE a.virtual_seller_id = :sellerId
                """).param("sellerId", sellerId)
                .query((rs, row) -> new Wallet(rs.getLong("id"), rs.getLong("account_id"),
                        rs.getInt("status"), rs.getInt("account_status"))).optional();
    }

    /** 只读查询启用的调用方账户 ID。 */
    public Optional<Long> findActiveAccountId(String userId) {
        return jdbc.sql("SELECT id FROM xhs_account WHERE user_id = :userId AND status = 1")
                .param("userId", userId).query(Long.class).optional();
    }

    /** 批量读取调用方自有或已授权的启用钱包，保留尚无余额行的钱包。 */
    public List<SellerBalance> findSellerBalances(long callerId, List<String> sellerIds, List<String> grantedSellers) {
        String ownership = grantedSellers.isEmpty() ? "a.id = :callerId"
                : "(a.id = :callerId OR a.virtual_seller_id IN (:grantedSellers))";
        var query = jdbc.sql("""
                SELECT a.virtual_seller_id, b.wallet_type, b.balance
                FROM xhs_account a JOIN xhs_wallet w ON w.account_id = a.id
                LEFT JOIN xhs_wallet_balance b ON b.wallet_id = w.id
                WHERE a.virtual_seller_id IN (:sellerIds) AND a.status = 1 AND w.status = 1
                  AND
                """ + ownership).param("callerId", callerId).param("sellerIds", sellerIds);
        if (!grantedSellers.isEmpty()) {
            query.param("grantedSellers", grantedSellers);
        }
        return query.query((rs, row) -> new SellerBalance(rs.getString("virtual_seller_id"),
                rs.getObject("wallet_type", Integer.class), rs.getBigDecimal("balance"))).list();
    }

    /** 按主账户和请求单号查询历史流水及其所属钱包和资金类型。 */
    public List<LedgerEntry> findRequestLedger(long callerId, String requestNo) {
        return jdbc.sql("""
                SELECT l.transfer_no, l.business_no, l.direction, b.wallet_id, b.wallet_type, l.amount
                FROM xhs_wallet_ledger l JOIN xhs_wallet_balance b ON b.id = l.balance_id
                WHERE l.caller_account_id = :callerId AND l.request_no = :requestNo
                """).param("callerId", callerId).param("requestNo", requestNo)
                .query((rs, row) -> new LedgerEntry(rs.getString("transfer_no"), rs.getString("business_no"),
                        rs.getString("direction"), rs.getLong("wallet_id"), rs.getInt("wallet_type"),
                        rs.getBigDecimal("amount"))).list();
    }

    /** 只读确认主账户请求有同单号的双边流水，且卖家钱包是其中一方。 */
    public boolean hasPostedTransfer(String userId, String requestNo, String sellerId) {
        return jdbc.sql("""
                SELECT EXISTS (
                    SELECT 1
                    FROM xhs_account caller
                    JOIN xhs_wallet_ledger outgoing ON outgoing.caller_account_id = caller.id
                        AND outgoing.request_no = :requestNo AND outgoing.direction = 'OUT'
                    JOIN xhs_wallet_ledger incoming ON incoming.caller_account_id = outgoing.caller_account_id
                        AND incoming.request_no = outgoing.request_no AND incoming.direction = 'IN'
                        AND incoming.transfer_no = outgoing.transfer_no
                    JOIN xhs_account seller ON seller.virtual_seller_id = :sellerId
                    JOIN xhs_wallet w ON w.account_id = seller.id
                    JOIN xhs_wallet_balance b ON b.wallet_id = w.id
                        AND b.id IN (outgoing.balance_id, incoming.balance_id)
                    WHERE caller.user_id = :userId
                )
                """).param("userId", userId).param("requestNo", requestNo).param("sellerId", sellerId)
                .query(Boolean.class).single();
    }

    /** 查询并锁定指定钱包和资金类型的余额行。 */
    public Optional<Balance> lockBalance(long walletId, int walletType) {
        return jdbc.sql("""
                SELECT id, balance FROM xhs_wallet_balance
                WHERE wallet_id = :walletId AND wallet_type = :walletType FOR UPDATE
                """).param("walletId", walletId).param("walletType", walletType)
                .query((rs, row) -> new Balance(rs.getLong("id"), rs.getBigDecimal("balance"))).optional();
    }

    /** 按余额行 ID 写入记账后的余额。 */
    public void updateBalance(long balanceId, BigDecimal after) {
        jdbc.sql("UPDATE xhs_wallet_balance SET balance = :balance WHERE id = :id")
                .param("balance", after).param("id", balanceId).update();
    }

    /** 写入一侧转账流水，记录资金方向、金额和记账前后余额。 */
    public void insertLedger(String transferNo, long callerId, String businessNo, String requestNo,
                             long balanceId, String direction, BigDecimal amount, BigDecimal before,
                             BigDecimal after) {
        jdbc.sql("""
                INSERT INTO xhs_wallet_ledger
                    (transfer_no, caller_account_id, business_no, request_no, balance_id, direction,
                     amount, balance_before, balance_after)
                VALUES (:transferNo, :callerId, :businessNo, :requestNo, :balanceId, :direction,
                        :amount, :before, :after)
                """).param("transferNo", transferNo).param("callerId", callerId)
                .param("businessNo", businessNo).param("requestNo", requestNo)
                .param("balanceId", balanceId).param("direction", direction).param("amount", amount)
                .param("before", before).param("after", after).update();
    }
}
