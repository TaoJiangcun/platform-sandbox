package com.example.project.xhs.model.entity;

import java.math.BigDecimal;

public final class XhsWalletRows {
    /** 禁止实例化用于归组钱包数据库行类型的外层类。 */
    private XhsWalletRows() {
    }

    public record Account(long id, int status) {
    }

    public record Wallet(long id, long ownerId, int status, int ownerStatus) {
    }

    public record Balance(long id, BigDecimal amount) {
    }

    public record SellerBalance(String sellerId, Integer walletType, BigDecimal amount) {
    }

    public record LedgerEntry(String transferNo, String businessNo, String direction, long walletId,
                              int walletType, BigDecimal amount) {
    }
}
