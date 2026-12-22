package com.example.project;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.project.model.dto.XhsTransferResponse;
import com.fasterxml.jackson.databind.JsonNode;
import java.math.BigDecimal;
import java.time.Duration;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import javax.sql.DataSource;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.core.io.FileSystemResource;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;

@EnabledIfEnvironmentVariable(named = "SANDBOX_TEST_REDIS_PORT", matches = "[0-9]+")
@EnabledIfEnvironmentVariable(named = "SANDBOX_TEST_MYSQL_PORT", matches = "[0-9]+")
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("mysql")
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class XhsTransferIntegrationTest {
    private static final String PATH = "/xhs/transfer";
    private static final String APP_A = "transfer-test-a";
    private static final String APP_B = "transfer-test-b";
    private static final String USER_A = "test-user-a";
    private static final String USER_B = "test-user-b";
    private static final String SELLER_A = "test-wallet-a";
    private static final String SELLER_B = "test-wallet-b";
    private static final String SUB_SELLER = "test-sub-wallet-a";

    @Autowired private TestRestTemplate http;
    @Autowired private DataSource database;
    @Autowired private JdbcTemplate jdbc;
    @Autowired private StringRedisTemplate redis;
    private String tokenA;
    private String tokenB;

    /** 将集成测试连接到隔离的 MySQL 和 Redis，并配置测试账户授权。 */
    @DynamicPropertySource
    static void services(DynamicPropertyRegistry properties) {
        properties.add("spring.data.redis.host", () -> "127.0.0.1");
        properties.add("spring.data.redis.port", () -> System.getenv("SANDBOX_TEST_REDIS_PORT"));
        properties.add("spring.datasource.url", () -> "jdbc:mysql://127.0.0.1:"
                + System.getenv("SANDBOX_TEST_MYSQL_PORT") + "/xhs_transfer_test?sslMode=REQUIRED");
        properties.add("spring.datasource.username", () -> "xhs_test");
        properties.add("spring.datasource.password", () -> "isolated-xhs-test");
        properties.add("sandbox.xhs.transfer.app-users[" + APP_A + "]", () -> USER_A);
        properties.add("sandbox.xhs.transfer.app-users[" + APP_B + "]", () -> USER_B);
        properties.add("sandbox.xhs.transfer.refund-sellers[" + USER_A + "][0]", () -> SUB_SELLER);
    }

    /** 创建钱包表，并录入主账户、子账户及各资金池的初始数据。 */
    @BeforeAll
    void createSchemaAndFixtures() {
        new ResourceDatabasePopulator(new FileSystemResource("sql/xhs_wallet_schema.sql")).execute(database);
        jdbc.update("INSERT INTO xhs_account (id, user_id, virtual_seller_id, name) VALUES (1, ?, ?, 'A'), (2, ?, ?, 'B')",
                USER_A, SELLER_A, USER_B, SELLER_B);
        jdbc.update("INSERT INTO xhs_account (id, virtual_seller_id, name) VALUES (3, ?, 'Sub A')", SUB_SELLER);
        jdbc.update("INSERT INTO xhs_wallet (id, account_id) VALUES (1, 1), (2, 2), (3, 3)");
        jdbc.update("""
                INSERT INTO xhs_wallet_balance (id, wallet_id, wallet_type, balance)
                VALUES (1, 1, 0, 100), (2, 2, 0, 50), (3, 1, 1, 20), (4, 2, 1, 10),
                       (5, 3, 0, 60), (6, 3, 4, 40)
                """);
    }

    /** 每个用例开始前恢复初始余额，并为两个应用重新签发令牌。 */
    @BeforeEach
    void resetFixtureBalancesAndIssueTokens() {
        jdbc.update("""
                UPDATE xhs_wallet_balance SET balance = CASE id
                    WHEN 1 THEN 100 WHEN 2 THEN 50 WHEN 3 THEN 20 WHEN 4 THEN 10 WHEN 5 THEN 60 WHEN 6 THEN 40 END
                """);
        tokenA = issue(APP_A);
        tokenB = issue(APP_B);
    }

    /** 验证跨账户双边记账，并确认请求单号按主账户隔离、仅匹配参数可重放。 */
    @Test
    void debitsAndCreditsDifferentAccountsAndReplaysOnlyMatchingRequests() {
        String request = requestNo();
        var first = transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 0, request, "100.00"));
        assertThat(first.success()).isTrue();
        assertThat(first.data().transferNo()).isNotBlank();
        assertThat(first.data().applyAmount()).isEqualTo("100");
        assertThat(first.data().actualAmount()).isEqualTo("100");
        balances(0, 150);
        assertThat(balance(3)).isEqualByComparingTo("20");
        assertThat(balance(4)).isEqualByComparingTo("10");
        assertThat(jdbc.queryForList("""
                SELECT direction FROM xhs_wallet_ledger
                WHERE request_no = ? AND transfer_no = ? ORDER BY id
                """, String.class, request, first.data().transferNo())).containsExactly("OUT", "IN");
        assertThat(jdbc.queryForList("""
                SELECT balance_before FROM xhs_wallet_ledger WHERE request_no = ? ORDER BY id
                """, BigDecimal.class, request)).containsExactly(new BigDecimal("100.000000"), new BigDecimal("50.000000"));

        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 0, request, "100")).data()).isEqualTo(first.data());
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 0, request, "99")).code()).isEqualTo(409);
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 1, request, "100")).code()).isEqualTo(409);
        assertThat(ledgerCount(request)).isEqualTo(2);

        var anotherCaller = transfer(tokenB, body(USER_B, SELLER_B, SELLER_A, 0, request, "10"));
        assertThat(anotherCaller.success()).isTrue();
        assertThat(anotherCaller.data().transferNo()).isNotEqualTo(first.data().transferNo());
        balances(10, 140);
        assertThat(ledgerCount(request)).isEqualTo(4);
    }

    /** 验证先鉴权再解析 JSON，并检查应用授权、钱包状态和令牌失效处理。 */
    @Test
    void rejectsInvalidTokensBeforeJsonAndEnforcesAppAndWalletPermissions() {
        String request = requestNo();
        String valid = body(USER_A, SELLER_A, SELLER_B, 0, request, "10");
        assertThat(transfer(null, "{").code()).isEqualTo(401);
        assertThat(transfer("unknown", valid).code()).isEqualTo(401);
        assertThat(transfer(tokenB, valid).code()).isEqualTo(403);
        assertThat(transfer(tokenA, body(USER_A, SELLER_B, SELLER_A, 0, request, "10")).code()).isEqualTo(403);
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, "missing", 0, request, "10")).code()).isEqualTo(403);
        jdbc.update("UPDATE xhs_wallet SET status = 0 WHERE id = 2");
        try {
            assertThat(transfer(tokenA, valid).code()).isEqualTo(403);
        } finally {
            jdbc.update("UPDATE xhs_wallet SET status = 1 WHERE id = 2");
        }
        assertThat(transfer(tokenA, "{").code()).isEqualTo(400);
        String replacement = issue(APP_A);
        assertThat(transfer(tokenA, valid).code()).isEqualTo(401);
        redis.expire("sandbox:xhs:token-app:" + replacement, Duration.ZERO);
        assertThat(transfer(replacement, valid).code()).isEqualTo(401);
        balances(100, 50);
        assertThat(ledgerCount(request)).isZero();
    }

    /** 验证缺少请求体、金额类型错误和重复字段分别走预期的业务错误路径且不记账。 */
    @Test
    void preservesBusinessErrorsForMissingOrStrictlyInvalidJson() {
        String request = requestNo();
        String valid = body(USER_A, SELLER_A, SELLER_B, 0, request, "10");
        String numericAmount = valid.replace("\"amount\":\"10\"", "\"amount\":10");
        String duplicateAmount = "{\"amount\":\"10\"," + valid.substring(1);

        assertThat(transfer(null, null).code()).isEqualTo(401);
        var missing = transfer(tokenA, null);
        assertThat(missing.code()).isEqualTo(400);
        assertThat(missing.msg()).isEqualTo("缺少转账请求");
        assertThat(missing.requestId()).isNotBlank();

        for (String invalid : List.of(numericAmount, duplicateAmount)) {
            var failure = transfer(tokenA, invalid);
            assertThat(failure.success()).isFalse();
            assertThat(failure.code()).isEqualTo(400);
            assertThat(failure.msg()).isEqualTo("转账请求 JSON 格式错误");
            assertThat(failure.data()).isNull();
        }
        balances(100, 50);
        assertThat(ledgerCount(request)).isZero();
    }

    /** 验证不合法的资金类型、金额或余额不足均不会改变余额或生成流水。 */
    @Test
    void rejectsInvalidTermsOrInsufficientFundsWithoutAnyPosting() {
        String request = requestNo();
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 3, request, "10")).code()).isEqualTo(400);
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 4, request, "10")).code()).isEqualTo(422);
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 0, request, "0")).code()).isEqualTo(400);
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 0, request, "0.0000001")).code()).isEqualTo(400);
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 0, request, "101")).code()).isEqualTo(422);
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 1, request, "21")).code()).isEqualTo(422);
        balances(100, 50);
        assertThat(ledgerCount(request)).isZero();
    }

    /** 验证授权子账户退回资金后，即使原资金池已清空，原请求仍可幂等重放。 */
    @Test
    void refundsFromTheAssignedSubAccountAndReplaysAfterItsBalanceIsDrained() {
        String request = requestNo();
        var original = transfer(tokenA, refundBody(0, request, "60.00"));
        assertThat(original.success()).isTrue();
        assertThat(original.data().actualAmount()).isEqualTo("60");
        refundBalances(160, 0);
        assertThat(balance(6)).isEqualByComparingTo("40");
        assertThat(jdbc.queryForList("""
                SELECT CONCAT(direction, ':', balance_id) FROM xhs_wallet_ledger
                WHERE caller_account_id = 1 AND request_no = ? ORDER BY id
                """, String.class, request)).containsExactly("OUT:5", "IN:1");

        assertThat(transfer(tokenA, refundBody(0, request, "60")).data()).isEqualTo(original.data());
        assertThat(transfer(tokenA, refundBody(0, request, "59")).code()).isEqualTo(409);
        refundBalances(160, 0);
        assertThat(ledgerCount(request)).isEqualTo(2);
    }

    /** 验证令牌缺失、主账户未授权或退款方向不合法时不会记账。 */
    @Test
    void rejectsRefundsWithoutTheMatchingTokenAndAllowedWalletDirection() {
        String request = requestNo();
        assertThat(transfer(null, refundBody(0, request, "10")).code()).isEqualTo(401);
        assertThat(transfer(tokenB, refundBody(0, request, "10")).code()).isEqualTo(403);
        assertThat(transfer(tokenB, body(USER_B, SUB_SELLER, SELLER_B, 0, request, "10")).code()).isEqualTo(403);
        assertThat(transfer(tokenA, body(USER_A, SELLER_B, SELLER_A, 0, request, "10")).code()).isEqualTo(403);
        assertThat(transfer(tokenA, body(USER_A, SUB_SELLER, SELLER_B, 0, request, "10")).code()).isEqualTo(403);
        assertThat(transfer(tokenA, body(USER_A, SELLER_A, SELLER_A, 0, request, "10")).code()).isEqualTo(400);
        refundBalances(100, 60);
        assertThat(ledgerCount(request)).isZero();
    }

    /** 验证任一钱包或退款子账户停用都会拒绝退款且不记账。 */
    @Test
    void rejectsRefundsWhenEitherWalletOrTheSubAccountIsDisabled() {
        String request = requestNo();
        for (int walletId : List.of(1, 3)) {
            jdbc.update("UPDATE xhs_wallet SET status = 0 WHERE id = ?", walletId);
            try {
                assertThat(transfer(tokenA, refundBody(0, request, "10")).code()).isEqualTo(403);
            } finally {
                jdbc.update("UPDATE xhs_wallet SET status = 1 WHERE id = ?", walletId);
            }
        }
        jdbc.update("UPDATE xhs_account SET status = 0 WHERE id = 3");
        try {
            assertThat(transfer(tokenA, refundBody(0, request, "10")).code()).isEqualTo(403);
        } finally {
            jdbc.update("UPDATE xhs_account SET status = 1 WHERE id = 3");
        }
        refundBalances(100, 60);
        assertThat(ledgerCount(request)).isZero();
    }

    /** 验证退款资金池未开通、余额不足或金额为零时均不记账。 */
    @Test
    void rejectsRefundsWithMissingFundsPoolsOrInvalidAmounts() {
        String request = requestNo();
        assertThat(transfer(tokenA, refundBody(0, request, "0")).code()).isEqualTo(400);
        assertThat(transfer(tokenA, refundBody(0, request, "61")).code()).isEqualTo(422);
        assertThat(transfer(tokenA, refundBody(1, request, "10")).code()).isEqualTo(422);
        assertThat(transfer(tokenA, refundBody(4, request, "10")).code()).isEqualTo(422);
        refundBalances(100, 60);
        assertThat(balance(3)).isEqualByComparingTo("20");
        assertThat(balance(6)).isEqualByComparingTo("40");
        assertThat(ledgerCount(request)).isZero();
    }

    /** 验证两个并发的相同请求返回同一结果，且只执行一次双边记账。 */
    @Test
    void concurrentIdenticalRequestsPostOnlyOnce() throws Exception {
        String request = requestNo();
        String json = body(USER_A, SELLER_A, SELLER_B, 0, request, "70");
        List<XhsTransferResponse> responses = submitTogether(json, json);
        assertThat(responses).allMatch(XhsTransferResponse::success);
        assertThat(responses.get(0).data()).isEqualTo(responses.get(1).data());
        balances(30, 120);
        assertThat(ledgerCount(request)).isEqualTo(2);
    }

    /** 验证两个不同的并发充值请求争用余额时只有一笔成功。 */
    @Test
    void concurrentDifferentRequestsCannotOverspend() throws Exception {
        String first = requestNo();
        String second = requestNo();
        var responses = submitTogether(body(USER_A, SELLER_A, SELLER_B, 0, first, "80"),
                body(USER_A, SELLER_A, SELLER_B, 0, second, "80"));
        assertThat(responses).extracting(XhsTransferResponse::code).containsExactlyInAnyOrder(0, 422);
        balances(20, 130);
        assertThat(ledgerCount(first) + ledgerCount(second)).isEqualTo(2);
    }

    /** 验证并发退款不会超扣子账户余额。 */
    @Test
    void concurrentRefundsCannotOverspendTheSubAccount() throws Exception {
        String first = requestNo();
        String second = requestNo();
        var responses = submitTogether(refundBody(0, first, "40"), refundBody(0, second, "40"));
        assertThat(responses).extracting(XhsTransferResponse::code).containsExactlyInAnyOrder(0, 422);
        refundBalances(140, 20);
        assertThat(ledgerCount(first) + ledgerCount(second)).isEqualTo(2);
    }

    /** 验证充值和退款在转入流水写入失败时整笔回滚，解除故障后可重试成功。 */
    @ParameterizedTest
    @ValueSource(booleans = {false, true})
    void rollsBackBothBalancesAndOutgoingLedgerIfIncomingInsertFails(boolean refund) {
        String request = requestNo();
        String json = refund ? refundBody(0, request, "30") : body(USER_A, SELLER_A, SELLER_B, 0, request, "30");
        jdbc.execute("""
                ALTER TABLE xhs_wallet_ledger ADD CONSTRAINT reject_test_incoming
                CHECK (direction <> 'IN' OR request_no <> '%s')
                """.formatted(request));
        try {
            assertThat(transfer(tokenA, json).code()).isEqualTo(503);
            balances(100, 50);
            assertThat(balance(5)).isEqualByComparingTo("60");
            assertThat(ledgerCount(request)).isZero();
        } finally {
            jdbc.execute("ALTER TABLE xhs_wallet_ledger DROP CHECK reject_test_incoming");
        }
        assertThat(transfer(tokenA, json).success()).isTrue();
        assertThat(ledgerCount(request)).isEqualTo(2);
    }

    /** 验证非现金划拨仅变更指定资金池，不影响双方现金余额。 */
    @Test
    void postsToTheSelectedFundsPoolWithoutTouchingCash() {
        String request = requestNo();
        var response = transfer(tokenA, body(USER_A, SELLER_A, SELLER_B, 1, request, "6.125"));
        assertThat(response.success()).isTrue();
        assertThat(response.data().actualAmount()).isEqualTo("6.125");
        balances(100, 50);
        assertThat(balance(3)).isEqualByComparingTo("13.875");
        assertThat(balance(4)).isEqualByComparingTo("16.125");
        assertThat(ledgerCount(request)).isEqualTo(2);
    }

    /** 验证 OpenAPI 文档描述退款限制、令牌请求头及转账请求和响应结构。 */
    @Test
    void documentsTheHeaderPayloadAndResponse() {
        JsonNode docs = http.getForObject("/v3/api-docs", JsonNode.class);
        JsonNode post = docs.path("paths").path(PATH).path("post");
        assertThat(post.path("description").asText()).contains("退款仅可从已授权的广告子账户");
        assertThat(post.path("parameters").get(0).path("name").asText()).isEqualTo("access-token");
        assertThat(post.path("requestBody").path("content").path("application/json").path("schema").path("$ref").asText())
                .endsWith("/XhsTransferRequest");
        assertThat(post.path("responses").path("200").path("content").path("application/json").path("schema").path("$ref").asText())
                .endsWith("/XhsTransferResponse");
    }

    /** 让两个请求从同一闸门并发发出，并在限定时间内收集响应。 */
    private List<XhsTransferResponse> submitTogether(String first, String second) throws Exception {
        var go = new CountDownLatch(1);
        try (var pool = Executors.newFixedThreadPool(2)) {
            var one = pool.submit(() -> { go.await(); return transfer(tokenA, first); });
            var two = pool.submit(() -> { go.await(); return transfer(tokenA, second); });
            go.countDown();
            return List.of(one.get(10, TimeUnit.SECONDS), two.get(10, TimeUnit.SECONDS));
        }
    }

    /** 调用令牌接口并提取指定测试应用的访问令牌。 */
    private String issue(String app) {
        var response = http.postForEntity("/xhs/oauth/token", new HttpEntity<>("""
                {"app_id":"%s","secret":"test-secret","auth_code":"test-code"}
                """.formatted(app), headers(null)), JsonNode.class);
        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        return response.getBody().path("data").path("access_token").asText();
    }

    /** 提交转账请求，确认 HTTP 200 后返回业务响应体。 */
    private XhsTransferResponse transfer(String token, String json) {
        var response = http.postForEntity(PATH, new HttpEntity<>(json, headers(token)), XhsTransferResponse.class);
        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        return response.getBody();
    }

    /** 构造 JSON 请求头，并在令牌非空时附带访问令牌。 */
    private HttpHeaders headers(String token) {
        var headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        if (token != null) {
            headers.set("access-token", token);
        }
        return headers;
    }

    /** 组装两个钱包使用同一资金类型的全额转账请求 JSON。 */
    private String body(String user, String from, String to, int type, String request, String amount) {
        return """
                {"user_id":"%s","from_wallet":{"virtual_seller_id":"%s","wallet_type":%d},
                "to_wallet":{"virtual_seller_id":"%s","wallet_type":%d},
                "business_no":"biz-%s","request_no":"%s","amount":"%s","partTransfer":false}
                """.formatted(user, from, type, to, type, request, request, amount);
    }

    /** 生成随机请求单号，避免不同用例意外命中历史流水。 */
    private String requestNo() {
        return UUID.randomUUID().toString();
    }

    /** 组装从授权子账户退回主账户钱包的请求 JSON。 */
    private String refundBody(int type, String request, String amount) {
        return body(USER_A, SUB_SELLER, SELLER_A, type, request, amount);
    }

    /** 统计指定请求单号在所有账户下的流水条数。 */
    private int ledgerCount(String request) {
        return jdbc.queryForObject("SELECT COUNT(*) FROM xhs_wallet_ledger WHERE request_no = ?", Integer.class, request);
    }

    /** 按余额行 ID 读取当前账面余额。 */
    private BigDecimal balance(int id) {
        return jdbc.queryForObject("SELECT balance FROM xhs_wallet_balance WHERE id = ?", BigDecimal.class, id);
    }

    /** 断言两个主账户钱包的现金余额。 */
    private void balances(int cashA, int cashB) {
        assertThat(balance(1)).isEqualByComparingTo(BigDecimal.valueOf(cashA));
        assertThat(balance(2)).isEqualByComparingTo(BigDecimal.valueOf(cashB));
    }

    /** 断言退款双方的现金余额，并确认另一主账户的余额未变。 */
    private void refundBalances(int agentCash, int subAccountCash) {
        balances(agentCash, 50);
        assertThat(balance(5)).isEqualByComparingTo(BigDecimal.valueOf(subAccountCash));
    }
}
