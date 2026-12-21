package com.example.project.service;

import com.example.project.config.XhsTransferProperties;
import com.example.project.mapper.XhsWalletMapper;
import com.example.project.model.dto.XhsTransferRequest;
import com.example.project.model.dto.XhsTransferResponse;
import com.example.project.model.dto.XhsTransferResponse.Data;
import com.example.project.model.entity.XhsWalletRows.Balance;
import com.example.project.model.entity.XhsWalletRows.LedgerEntry;
import com.example.project.model.entity.XhsWalletRows.Wallet;
import com.fasterxml.jackson.core.JsonParser;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.ObjectReader;
import com.fasterxml.jackson.databind.cfg.CoercionAction;
import com.fasterxml.jackson.databind.cfg.CoercionInputShape;
import com.fasterxml.jackson.databind.type.LogicalType;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DataAccessException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.TransactionException;
import org.springframework.transaction.support.TransactionTemplate;

@Service
@Profile("mysql")
@EnableConfigurationProperties(XhsTransferProperties.class)
public class XhsTransferService {
    private static final Logger LOG = LoggerFactory.getLogger(XhsTransferService.class);
    private static final Set<Integer> WALLET_TYPES = Set.of(0, 1, 4);
    private static final Pattern AMOUNT = Pattern.compile("[0-9]{1,14}(?:\\.[0-9]{1,6})?");
    private static final BigDecimal MAX_BALANCE = new BigDecimal("99999999999999.999999");

    private final XhsTokenService tokens;
    private final XhsWalletMapper wallets;
    private final XhsTransferProperties permissions;
    private final ObjectReader requestReader;
    private final TransactionTemplate transactions;

    public XhsTransferService(XhsTokenService tokens, XhsWalletMapper wallets, XhsTransferProperties permissions,
                              ObjectMapper mapper, PlatformTransactionManager transactionManager) {
        this.tokens = tokens;
        this.wallets = wallets;
        this.permissions = permissions;
        this.requestReader = transferReader(mapper);
        this.transactions = new TransactionTemplate(transactionManager);
        this.transactions.setIsolationLevel(TransactionDefinition.ISOLATION_READ_COMMITTED);
    }

    public XhsTransferResponse transfer(String token, byte[] body) {
        String responseId = newReference();
        try {
            String appId = authenticateCaller(token);
            XhsTransferRequest request = readRequest(body);
            authorizeCaller(appId, request.userId());
            return successResponse(responseId, executeInTransaction(request));
        } catch (Rejected failure) {
            return failureResponse(responseId, failure.code, failure.getMessage());
        } catch (DataAccessException | TransactionException failure) {
            return unavailableResponse(responseId, failure);
        }
    }

    private String authenticateCaller(String token) {
        return tokens.authenticate(token).orElseThrow(() -> rejected(401, "access_token错误"));
    }

    private static ObjectReader transferReader(ObjectMapper mapper) {
        ObjectMapper strict = mapper.copy();
        strict.coercionConfigFor(LogicalType.Textual)
                .setCoercion(CoercionInputShape.Integer, CoercionAction.Fail)
                .setCoercion(CoercionInputShape.Float, CoercionAction.Fail)
                .setCoercion(CoercionInputShape.Boolean, CoercionAction.Fail);
        strict.coercionConfigFor(LogicalType.Integer).setCoercion(CoercionInputShape.String, CoercionAction.Fail);
        strict.coercionConfigFor(LogicalType.Boolean)
                .setCoercion(CoercionInputShape.String, CoercionAction.Fail)
                .setCoercion(CoercionInputShape.Integer, CoercionAction.Fail);
        return strict.readerFor(XhsTransferRequest.class).with(JsonParser.Feature.STRICT_DUPLICATE_DETECTION)
                .with(DeserializationFeature.FAIL_ON_TRAILING_TOKENS,
                DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES)
                .without(DeserializationFeature.ACCEPT_FLOAT_AS_INT);
    }

    private XhsTransferRequest readRequest(byte[] body) {
        if (body == null) {
            throw rejected(400, "缺少转账请求");
        }
        try {
            XhsTransferRequest request = requestReader.readValue(body);
            validateParticipants(request);
            return request;
        } catch (IOException malformedJson) {
            throw rejected(400, "转账请求 JSON 格式错误");
        }
    }

    private void validateParticipants(XhsTransferRequest request) {
        if (request == null || !validId(request.userId()) || request.fromWallet() == null
                || !validId(request.fromWallet().virtualSellerId()) || request.toWallet() == null
                || !validId(request.toWallet().virtualSellerId())) {
            throw rejected(400, "主账户和两侧钱包 ID 必填，且最长 64 字符");
        }
    }

    private void authorizeCaller(String appId, String userId) {
        if (!userId.equals(permissions.appUsers().get(appId))) {
            throw rejected(403, "该应用未授权操作此主账户");
        }
    }

    private Data executeInTransaction(XhsTransferRequest request) {
        return transactions.execute(status -> replayOrPost(prepareTransfer(request)));
    }

    private ValidatedTransfer prepareTransfer(XhsTransferRequest request) {
        long callerId = lockActiveCaller(request.userId());
        Wallet from = activeWallet(request.fromWallet().virtualSellerId());
        Wallet to = activeWallet(request.toWallet().virtualSellerId());
        authorizeDirection(request, callerId, from, to);
        return validateTerms(request, callerId, from.id(), to.id());
    }

    private long lockActiveCaller(String userId) {
        // Even conflicting retries with different wallets share this caller lock.
        return wallets.lockAccount(userId).filter(account -> account.status() == 1)
                .orElseThrow(() -> rejected(403, "主账户不存在或已停用")).id();
    }

    private Wallet activeWallet(String sellerId) {
        return wallets.findWallet(sellerId).filter(wallet -> wallet.status() == 1 && wallet.ownerStatus() == 1)
                .orElseThrow(() -> rejected(403, "钱包不存在或已停用"));
    }

    private void authorizeDirection(XhsTransferRequest request, long callerId, Wallet from, Wallet to) {
        if (from.id() == to.id()) {
            throw rejected(400, "转入和转出钱包不能相同");
        }
        if (from.ownerId() == callerId) {
            return;
        }
        if (to.ownerId() == callerId && permissions.refundSellers().getOrDefault(request.userId(), Set.of())
                .contains(request.fromWallet().virtualSellerId())) {
            return;
        }
        throw rejected(403, "主账户无权按此方向在两个钱包之间划拨");
    }

    private ValidatedTransfer validateTerms(XhsTransferRequest request, long callerId, long fromId, long toId) {
        if (!validId(request.businessNo()) || !validId(request.requestNo())) {
            throw rejected(400, "business_no 和 request_no 必填，且最长 64 字符");
        }
        Integer type = request.fromWallet().walletType();
        if (type == null || !WALLET_TYPES.contains(type) || !type.equals(request.toWallet().walletType())) {
            throw rejected(400, "两侧 wallet_type 必须相同，且只能为 0、1 或 4");
        }
        if (Boolean.TRUE.equals(request.partTransfer())) {
            throw rejected(400, "沙箱不支持部分转账");
        }
        BigDecimal amount = validateAmount(request.amount());
        return new ValidatedTransfer(callerId, fromId, toId, type, request.businessNo(), request.requestNo(), amount);
    }

    private BigDecimal validateAmount(String value) {
        if (value == null || !AMOUNT.matcher(value).matches()) {
            throw rejected(400, "amount 必须是最多 14 位整数、6 位小数的十进制字符串");
        }
        BigDecimal amount = new BigDecimal(value);
        if (amount.signum() <= 0) {
            throw rejected(400, "amount 必须大于零");
        }
        return amount;
    }

    private Data replayOrPost(ValidatedTransfer transfer) {
        var previous = wallets.findRequestLedger(transfer.callerId(), transfer.requestNo());
        return previous.isEmpty() ? moveFunds(transfer) : replay(previous, transfer);
    }

    private Data replay(List<LedgerEntry> entries, ValidatedTransfer transfer) {
        LedgerEntry out = entry(entries, "OUT");
        LedgerEntry in = entry(entries, "IN");
        if (entries.size() != 2 || !out.transferNo().equals(in.transferNo())) {
            throw new DataIntegrityViolationException("Inconsistent transfer ledger");
        }
        if (!matches(out, transfer, transfer.fromId()) || !matches(in, transfer, transfer.toId())) {
            throw rejected(409, "request_no 已用于不同的转账参数");
        }
        return completed(out.transferNo(), out.amount());
    }

    private LedgerEntry entry(List<LedgerEntry> entries, String direction) {
        return entries.stream().filter(entry -> direction.equals(entry.direction())).findFirst()
                .orElseThrow(() -> new DataIntegrityViolationException("Missing transfer ledger entry"));
    }

    private boolean matches(LedgerEntry entry, ValidatedTransfer transfer, long walletId) {
        return entry.businessNo().equals(transfer.businessNo()) && entry.walletId() == walletId
                && entry.walletType() == transfer.walletType() && entry.amount().compareTo(transfer.amount()) == 0;
    }

    private Data moveFunds(ValidatedTransfer transfer) {
        LockedBalances balances = lockBalances(transfer);
        BigDecimal debitAfter = balances.debit().amount().subtract(transfer.amount());
        BigDecimal creditAfter = balances.credit().amount().add(transfer.amount());
        validateBalanceChanges(debitAfter, creditAfter);
        String transferNo = newReference();
        postEntry(transfer, transferNo, balances.debit(), "OUT", debitAfter);
        postEntry(transfer, transferNo, balances.credit(), "IN", creditAfter);
        return completed(transferNo, transfer.amount());
    }

    private LockedBalances lockBalances(ValidatedTransfer transfer) {
        // Lock both balance rows in wallet-ID order, regardless of the direction of the transfer.
        boolean debitFirst = transfer.fromId() < transfer.toId();
        Balance first = lockBalance(debitFirst ? transfer.fromId() : transfer.toId(), transfer.walletType());
        Balance second = lockBalance(debitFirst ? transfer.toId() : transfer.fromId(), transfer.walletType());
        return debitFirst ? new LockedBalances(first, second) : new LockedBalances(second, first);
    }

    private void validateBalanceChanges(BigDecimal debitAfter, BigDecimal creditAfter) {
        if (debitAfter.signum() < 0) {
            throw rejected(422, "转出钱包资金余额不足");
        }
        if (creditAfter.compareTo(MAX_BALANCE) > 0) {
            throw rejected(422, "转入钱包余额将超过上限");
        }
    }

    private Balance lockBalance(long walletId, int type) {
        return wallets.lockBalance(walletId, type).orElseThrow(() -> rejected(422, "钱包未开通该资金类型"));
    }

    private void postEntry(ValidatedTransfer transfer, String transferNo, Balance balance, String direction,
                           BigDecimal after) {
        wallets.updateBalance(balance.id(), after);
        wallets.insertLedger(transferNo, transfer.callerId(), transfer.businessNo(), transfer.requestNo(),
                balance.id(), direction, transfer.amount(), balance.amount(), after);
    }

    private Data completed(String transferNo, BigDecimal amount) {
        String text = amount.stripTrailingZeros().toPlainString();
        return new Data(transferNo, text, text);
    }

    private XhsTransferResponse successResponse(String responseId, Data data) {
        return new XhsTransferResponse(true, 0, null, responseId, data);
    }

    private XhsTransferResponse failureResponse(String responseId, int code, String message) {
        return new XhsTransferResponse(false, code, message, responseId, null);
    }

    private XhsTransferResponse unavailableResponse(String responseId, RuntimeException failure) {
        LOG.warn("Sandbox transfer {} could not be processed: {}", responseId, failure.getClass().getSimpleName());
        return failureResponse(responseId, 503, "转账暂时无法处理");
    }

    private String newReference() {
        return UUID.randomUUID().toString();
    }

    private boolean validId(String value) {
        return value != null && !value.isBlank() && value.length() <= 64 && value.equals(value.strip());
    }

    private static Rejected rejected(int code, String reason) {
        return new Rejected(code, reason);
    }

    private record ValidatedTransfer(long callerId, long fromId, long toId, int walletType, String businessNo,
                                     String requestNo, BigDecimal amount) {
    }

    private record LockedBalances(Balance debit, Balance credit) {
    }

    private static final class Rejected extends RuntimeException {
        private final int code;

        private Rejected(int code, String reason) {
            super(reason);
            this.code = code;
        }
    }
}
