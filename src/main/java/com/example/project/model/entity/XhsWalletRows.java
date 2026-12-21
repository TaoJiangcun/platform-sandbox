package com.example.project.model.entity;

import java.math.BigDecimal;

public final class XhsWalletRows {
    private XhsWalletRows() {
    }

    public record Account(long id, int status) {
    }

    public record Wallet(long id, long ownerId, int status, int ownerStatus) {
    }

    public record Balance(long id, BigDecimal amount) {
    }

    public record LedgerEntry(String transferNo, String businessNo, String direction, long walletId,
                              int walletType, BigDecimal amount) {
    }
}
