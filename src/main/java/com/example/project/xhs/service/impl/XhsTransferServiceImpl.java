package com.example.project.xhs.service.impl;

import com.example.project.xhs.config.XhsTransferProperties;
import com.example.project.xhs.mapper.XhsWalletMapper;
import com.example.project.xhs.model.dto.XhsTransferQueryRequest;
import com.example.project.xhs.model.dto.XhsTransferQueryResponse;
import com.example.project.xhs.model.dto.XhsTransferRequest;
import com.example.project.xhs.model.dto.XhsTransferResponse;
import com.example.project.xhs.model.dto.XhsTransferResponse.Data;
import com.example.project.xhs.model.dto.XhsWalletBalanceQueryRequest;
import com.example.project.xhs.model.dto.XhsWalletBalanceQueryResponse;
import com.example.project.xhs.model.dto.XhsWalletBalanceQueryResponse.FundBalance;
import com.example.project.xhs.model.dto.XhsWalletBalanceQueryResponse.WalletBalance;
import com.example.project.xhs.model.entity.XhsWalletRows.Balance;
import com.example.project.xhs.model.entity.XhsWalletRows.LedgerEntry;
import com.example.project.xhs.model.entity.XhsWalletRows.SellerBalance;
import com.example.project.xhs.model.entity.XhsWalletRows.Wallet;
import com.example.project.xhs.service.XhsTokenService;
import com.example.project.xhs.service.XhsTransferService;
import com.fasterxml.jackson.core.JsonParser;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.ObjectReader;
import com.fasterxml.jackson.databind.cfg.CoercionAction;
import com.fasterxml.jackson.databind.cfg.CoercionInputShape;
import com.fasterxml.jackson.databind.type.LogicalType;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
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
public class XhsTransferServiceImpl implements XhsTransferService {
    private static final Logger LOG = LoggerFactory.getLogger(XhsTransferServiceImpl.class);
    private static final Set<Integer> WALLET_TYPES = Set.of(0, 1, 4);
    private static final List<Integer> BALANCE_TYPES = List.of(0, 1, 4);
    private static final Pattern AMOUNT = Pattern.compile("[0-9]{1,14}(?:\\.[0-9]{1,6})?");
    private static final BigDecimal MAX_BALANCE = new BigDecimal("99999999999999.999999");
    private static final int QUERY_FAILURE_CODE = 40001;

    private final XhsTokenService tokens;
    private final XhsWalletMapper wallets;
    private final XhsTransferProperties permissions;
    private final ObjectReader requestReader;
    private final ObjectReader queryReader;
    private final ObjectReader balanceQueryReader;
    private final TransactionTemplate transactions;

    /** 初始化严格的转账、查单及余额查询请求解析器和读已提交事务模板。 */
    public XhsTransferServiceImpl(XhsTokenService tokens, XhsWalletMapper wallets, XhsTransferProperties permissions,
                                  ObjectMapper mapper, PlatformTransactionManager transactionManager) {
        this.tokens = tokens;
        this.wallets = wallets;
        this.permissions = permissions;
        this.requestReader = strictReader(mapper, XhsTransferRequest.class);
        this.queryReader = strictReader(mapper, XhsTransferQueryRequest.class);
        this.balanceQueryReader = strictReader(mapper, XhsWalletBalanceQueryRequest.class);
        this.transactions = new TransactionTemplate(transactionManager);
        this.transactions.setIsolationLevel(TransactionDefinition.ISOLATION_READ_COMMITTED);
    }

    /** 先验证令牌，再解析请求并核对权限，最后在事务中处理划拨。 */
    @Override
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

    /** 认证并确认账户授权，再查询已入账转账；不根据缺失流水推断转账状态。 */
    @Override
    public XhsTransferQueryResponse queryTransfer(String token, byte[] body) {
        try {
            String appId = authenticateCaller(token);
            XhsTransferQueryRequest request = readQueryRequest(body);
            authorizeCaller(appId, request.userId());
            return queryPostedTransfer(request);
        } catch (Rejected failure) {
            return queryFailure(newReference(), failure.getMessage());
        } catch (DataAccessException failure) {
            String responseId = newReference();
            LOG.warn("Sandbox transfer query {} could not be processed: {}", responseId,
                    failure.getClass().getSimpleName());
            return queryFailure(responseId, "查询失败");
        }
    }

    /** 认证调用方并读取授权钱包余额，业务结果沿用 Semple 的查询响应结构。 */
    @Override
    public XhsWalletBalanceQueryResponse queryWalletBalance(String token, byte[] body) {
        try {
            String appId = authenticateCaller(token);
            XhsWalletBalanceQueryRequest request = readBalanceQueryRequest(body);
            authorizeCaller(appId, request.userId());
            return findWalletBalances(request);
        } catch (Rejected failure) {
            return balanceQueryFailure(newReference(), failure.getMessage());
        } catch (DataAccessException failure) {
            String responseId = newReference();
            LOG.warn("Sandbox wallet balance query {} could not be processed: {}", responseId,
                    failure.getClass().getSimpleName());
            return balanceQueryFailure(responseId, "查询失败");
        }
    }

    /** 校验余额查询体，要求存在有效的调用方 ID 和至少一个有效的卖家 ID。 */
    private XhsWalletBalanceQueryRequest readBalanceQueryRequest(byte[] body) {
        if (body == null) {
            throw rejected(400, "缺少余额查询请求");
        }
        try {
            XhsWalletBalanceQueryRequest request = balanceQueryReader.readValue(body);
            if (request == null || !validId(request.userId()) || request.virtualSellerIds() == null
                    || request.virtualSellerIds().isEmpty()
                    || request.virtualSellerIds().stream().anyMatch(id -> !validId(id))) {
                throw rejected(400, "user_id 和 virtual_seller_id_list 必填，ID 最长 64 字符");
            }
            return request;
        } catch (IOException malformedJson) {
            throw rejected(400, "余额查询请求 JSON 格式错误");
        }
    }

    /** 只读查找启用的调用方和可访问钱包，按请求顺序返回去重后的余额。 */
    private XhsWalletBalanceQueryResponse findWalletBalances(XhsWalletBalanceQueryRequest request) {
        long callerId = wallets.findActiveAccountId(request.userId())
                .orElseThrow(() -> rejected(403, "主账户不存在或已停用"));
        List<String> sellerIds = request.virtualSellerIds().stream().distinct().toList();
        Set<String> grants = permissions.refundSellers().getOrDefault(request.userId(), Set.of());
        List<String> grantedSellers = sellerIds.stream().filter(grants::contains).toList();
        Map<String, Map<Integer, BigDecimal>> amountsBySeller = new HashMap<>();
        for (SellerBalance row : wallets.findSellerBalances(callerId, sellerIds, grantedSellers)) {
            var amounts = amountsBySeller.computeIfAbsent(row.sellerId(), ignored -> new HashMap<>());
            if (row.walletType() != null) {
                amounts.put(row.walletType(), row.amount());
            }
        }
        List<WalletBalance> balances = sellerIds.stream().filter(amountsBySeller::containsKey)
                .map(id -> new WalletBalance(id, fundBalances(amountsBySeller.get(id)))).toList();
        return new XhsWalletBalanceQueryResponse(true, null, null, null,
                new XhsWalletBalanceQueryResponse.Data(balances));
    }

    /** 将未开通类型补零，用普通十进制字符串保留余额精度。 */
    private List<FundBalance> fundBalances(Map<Integer, BigDecimal> amounts) {
        return BALANCE_TYPES.stream().map(type -> {
            BigDecimal amount = amounts.getOrDefault(type, BigDecimal.ZERO).stripTrailingZeros();
            return new FundBalance(type, amount.setScale(Math.max(2, amount.scale())).toPlainString());
        }).toList();
    }

    /** 返回余额查询失败的业务码和诊断编号，不附带余额数据。 */
    private XhsWalletBalanceQueryResponse balanceQueryFailure(String responseId, String message) {
        return new XhsWalletBalanceQueryResponse(false, QUERY_FAILURE_CODE, message, responseId, null);
    }

    /** 校验查单 JSON 及三个必填标识，拒绝缺失、超长或类型不符的参数。 */
    private XhsTransferQueryRequest readQueryRequest(byte[] body) {
        if (body == null) {
            throw rejected(400, "缺少查单请求");
        }
        try {
            XhsTransferQueryRequest request = queryReader.readValue(body);
            if (request == null || !validId(request.userId()) || !validId(request.virtualSellerId())
                    || !validId(request.requestNo())) {
                throw rejected(400, "user_id、virtual_seller_id 和 request_no 必填，且最长 64 字符");
            }
            return request;
        } catch (IOException malformedJson) {
            throw rejected(400, "查单请求 JSON 格式错误");
        }
    }

    /** 仅对已核实的双边流水返回转账成功。 */
    private XhsTransferQueryResponse queryPostedTransfer(XhsTransferQueryRequest request) {
        if (!wallets.hasPostedTransfer(request.userId(), request.requestNo(), request.virtualSellerId())) {
            return queryFailure(newReference(), "查询失败");
        }
        return new XhsTransferQueryResponse(true, null, null, null, new XhsTransferQueryResponse.Data("SUCCESS"));
    }

    /** 返回查询失败的业务码和请求编号，不附带转账状态。 */
    private XhsTransferQueryResponse queryFailure(String responseId, String message) {
        return new XhsTransferQueryResponse(false, QUERY_FAILURE_CODE, message, responseId, null);
    }

    /** 验证沙箱访问令牌并返回对应的应用 ID。 */
    private String authenticateCaller(String token) {
        return tokens.authenticate(token).orElseThrow(() -> rejected(401, "access_token错误"));
    }

    /** 为指定请求类型创建解析器，拒绝隐式类型转换、重复字段、未知字段和尾随内容。 */
    private static ObjectReader strictReader(ObjectMapper mapper, Class<?> requestType) {
        ObjectMapper strict = mapper.copy();
        strict.coercionConfigFor(LogicalType.Textual)
                .setCoercion(CoercionInputShape.Integer, CoercionAction.Fail)
                .setCoercion(CoercionInputShape.Float, CoercionAction.Fail)
                .setCoercion(CoercionInputShape.Boolean, CoercionAction.Fail);
        strict.coercionConfigFor(LogicalType.Integer).setCoercion(CoercionInputShape.String, CoercionAction.Fail);
        strict.coercionConfigFor(LogicalType.Boolean)
                .setCoercion(CoercionInputShape.String, CoercionAction.Fail)
                .setCoercion(CoercionInputShape.Integer, CoercionAction.Fail);
        return strict.readerFor(requestType).with(JsonParser.Feature.STRICT_DUPLICATE_DETECTION)
                .with(DeserializationFeature.FAIL_ON_TRAILING_TOKENS,
                DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES)
                .without(DeserializationFeature.ACCEPT_FLOAT_AS_INT);
    }

    /** 解析请求体并校验参与方标识，区分请求体缺失与 JSON 格式错误。 */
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

    /** 检查主账户 ID 和两侧钱包的虚拟卖家 ID 是否齐全、合规。 */
    private void validateParticipants(XhsTransferRequest request) {
        if (request == null || !validId(request.userId()) || request.fromWallet() == null
                || !validId(request.fromWallet().virtualSellerId()) || request.toWallet() == null
                || !validId(request.toWallet().virtualSellerId())) {
            throw rejected(400, "主账户和两侧钱包 ID 必填，且最长 64 字符");
        }
    }

    /** 确认该应用已获准操作请求指定的主账户。 */
    private void authorizeCaller(String appId, String userId) {
        if (!userId.equals(permissions.appUsers().get(appId))) {
            throw rejected(403, "该应用未授权操作此主账户");
        }
    }

    /** 将账户加锁、幂等检查及双边记账放在同一个事务中执行。 */
    private Data executeInTransaction(XhsTransferRequest request) {
        return transactions.execute(status -> replayOrPost(prepareTransfer(request)));
    }

    /** 锁定主账户，查询可用钱包，并验证划拨方向和转账条件。 */
    private ValidatedTransfer prepareTransfer(XhsTransferRequest request) {
        long callerId = lockActiveCaller(request.userId());
        Wallet from = activeWallet(request.fromWallet().virtualSellerId());
        Wallet to = activeWallet(request.toWallet().virtualSellerId());
        authorizeDirection(request, callerId, from, to);
        return validateTerms(request, callerId, from.id(), to.id());
    }

    /** 锁定启用的主账户，使同一主账户的转账请求串行处理。 */
    private long lockActiveCaller(String userId) {
        // Even conflicting retries with different wallets share this caller lock.
        return wallets.lockAccount(userId).filter(account -> account.status() == 1)
                .orElseThrow(() -> rejected(403, "主账户不存在或已停用")).id();
    }

    /** 查询钱包，并要求钱包和所属账户均处于启用状态。 */
    private Wallet activeWallet(String sellerId) {
        return wallets.findWallet(sellerId).filter(wallet -> wallet.status() == 1 && wallet.ownerStatus() == 1)
                .orElseThrow(() -> rejected(403, "钱包不存在或已停用"));
    }

    /** 禁止同钱包划拨，只允许主账户自有钱包转出，或授权子账户退回主账户钱包。 */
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

    /** 校验单号、两侧资金类型、全额划拨要求及金额，组装记账参数。 */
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

    /** 解析符合位数限制且大于零的十进制金额字符串。 */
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

    /** 根据主账户和请求单号决定重放原结果还是执行新记账。 */
    private Data replayOrPost(ValidatedTransfer transfer) {
        var previous = wallets.findRequestLedger(transfer.callerId(), transfer.requestNo());
        return previous.isEmpty() ? moveFunds(transfer) : replay(previous, transfer);
    }

    /** 核对原转账的双边流水及请求参数，完全匹配时返回原结果。 */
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

    /** 查找指定方向的流水，缺失时报告数据完整性错误。 */
    private LedgerEntry entry(List<LedgerEntry> entries, String direction) {
        return entries.stream().filter(entry -> direction.equals(entry.direction())).findFirst()
                .orElseThrow(() -> new DataIntegrityViolationException("Missing transfer ledger entry"));
    }

    /** 比对业务单号、钱包、资金类型和金额，金额比较忽略小数尾零。 */
    private boolean matches(LedgerEntry entry, ValidatedTransfer transfer, long walletId) {
        return entry.businessNo().equals(transfer.businessNo()) && entry.walletId() == walletId
                && entry.walletType() == transfer.walletType() && entry.amount().compareTo(transfer.amount()) == 0;
    }

    /** 锁定双边余额并校验变动后金额，再完成扣款、入账和双边流水记录。 */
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

    /** 按钱包 ID 升序加锁，再按转出、转入顺序返回余额。 */
    private LockedBalances lockBalances(ValidatedTransfer transfer) {
        // Lock both balance rows in wallet-ID order, regardless of the direction of the transfer.
        boolean debitFirst = transfer.fromId() < transfer.toId();
        Balance first = lockBalance(debitFirst ? transfer.fromId() : transfer.toId(), transfer.walletType());
        Balance second = lockBalance(debitFirst ? transfer.toId() : transfer.fromId(), transfer.walletType());
        return debitFirst ? new LockedBalances(first, second) : new LockedBalances(second, first);
    }

    /** 拒绝转出余额为负或转入余额超出存储上限的划拨。 */
    private void validateBalanceChanges(BigDecimal debitAfter, BigDecimal creditAfter) {
        if (debitAfter.signum() < 0) {
            throw rejected(422, "转出钱包资金余额不足");
        }
        if (creditAfter.compareTo(MAX_BALANCE) > 0) {
            throw rejected(422, "转入钱包余额将超过上限");
        }
    }

    /** 锁定指定资金类型的余额，拒绝未开通该资金类型的钱包。 */
    private Balance lockBalance(long walletId, int type) {
        return wallets.lockBalance(walletId, type).orElseThrow(() -> rejected(422, "钱包未开通该资金类型"));
    }

    /** 更新一侧余额并追加包含变动前后余额的流水。 */
    private void postEntry(ValidatedTransfer transfer, String transferNo, Balance balance, String direction,
                           BigDecimal after) {
        wallets.updateBalance(balance.id(), after);
        wallets.insertLedger(transferNo, transfer.callerId(), transfer.businessNo(), transfer.requestNo(),
                balance.id(), direction, transfer.amount(), balance.amount(), after);
    }

    /** 将全额划拨的申请金额和实际金额统一格式化为无多余尾零的十进制字符串。 */
    private Data completed(String transferNo, BigDecimal amount) {
        String text = amount.stripTrailingZeros().toPlainString();
        return new Data(transferNo, text, text);
    }

    /** 封装成功响应，附带响应标识和已完成的转账数据。 */
    private XhsTransferResponse successResponse(String responseId, Data data) {
        return new XhsTransferResponse(true, 0, null, responseId, data);
    }

    /** 封装失败响应，只返回响应标识、业务错误码和说明，不附带转账数据。 */
    private XhsTransferResponse failureResponse(String responseId, int code, String message) {
        return new XhsTransferResponse(false, code, message, responseId, null);
    }

    /** 记录数据访问或事务异常的类型，并返回不暴露底层细节的失败响应。 */
    private XhsTransferResponse unavailableResponse(String responseId, RuntimeException failure) {
        LOG.warn("Sandbox transfer {} could not be processed: {}", responseId, failure.getClass().getSimpleName());
        return failureResponse(responseId, 503, "转账暂时无法处理");
    }

    /** 为响应标识或转账流水号生成随机 UUID。 */
    private String newReference() {
        return UUID.randomUUID().toString();
    }

    /** 检查标识非空白、长度不超过 64 字符且首尾无空白。 */
    private boolean validId(String value) {
        return value != null && !value.isBlank() && value.length() <= 64 && value.equals(value.strip());
    }

    /** 创建携带业务错误码和说明的转账拒绝异常。 */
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

        /** 保存业务错误码，并将拒绝原因作为异常消息。 */
        private Rejected(int code, String reason) {
            super(reason);
            this.code = code;
        }
    }
}
