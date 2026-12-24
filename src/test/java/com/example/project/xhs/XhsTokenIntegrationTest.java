package com.example.project.xhs;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.project.xhs.service.XhsTokenService;
import com.fasterxml.jackson.databind.JsonNode;
import java.util.concurrent.ThreadLocalRandom;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;

@EnabledIfEnvironmentVariable(named = "SANDBOX_TEST_REDIS_PORT", matches = "[0-9]+")
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class XhsTokenIntegrationTest {
    private static final String PATH = "/xhs/oauth/token";
    private static final String KEY_PREFIX = "sandbox:xhs:access-token:";

    @Autowired
    private TestRestTemplate http;

    @Autowired
    private StringRedisTemplate redis;

    @Autowired
    private XhsTokenService tokens;

    /** 将令牌集成测试指向本机隔离的 Redis 实例。 */
    @DynamicPropertySource
    static void redisProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.data.redis.host", () -> "127.0.0.1");
        registry.add("spring.data.redis.port", () -> System.getenv("SANDBOX_TEST_REDIS_PORT"));
    }

    /** 验证令牌首次签发、同应用轮换、其他应用隔离和失败请求不改写令牌。 */
    @Test
    void issuesAndReplacesOnlyTheRequestedAppsToken() {
        long appId = ThreadLocalRandom.current().nextLong(1, Long.MAX_VALUE - 1);
        long otherAppId = appId + 1;
        String key = KEY_PREFIX + appId;
        String otherKey = KEY_PREFIX + otherAppId;

        JsonNode first = issue("""
                {"app_id":" %d ","secret":"test-secret","auth_code":"test-code"}
                """.formatted(appId));
        assertThat(first.path("app_id").asText()).isEqualTo(Long.toString(appId));
        assertThat(first.path("user_id").asText()).isNotBlank();
        assertThat(first.path("virtual_seller_id").asText()).isNotBlank();
        String firstToken = first.path("access_token").asText();
        assertThat(redis.opsForValue().get(key)).isEqualTo(firstToken);
        assertThat(tokens.authenticate(firstToken)).contains(Long.toString(appId));

        String otherToken = issue("""
                {"app_id":"%d","secret":"test-secret","auth_code":"test-code"}
                """.formatted(otherAppId)).path("access_token").asText();

        JsonNode second = issue("""
                {"app_id":%d,"secret":"test-secret","refresh_token":"%s"}
                """.formatted(appId, first.path("refresh_token").asText()));
        String secondToken = second.path("access_token").asText();
        assertThat(second.path("app_id").asText()).isEqualTo(Long.toString(appId));
        assertThat(secondToken).isNotEqualTo(firstToken);
        assertThat(second.has("user_id")).isFalse();
        assertThat(redis.opsForValue().get(key)).isEqualTo(secondToken);
        assertThat(redis.opsForValue().get(otherKey)).isEqualTo(otherToken);
        assertThat(tokens.authenticate(firstToken)).isEmpty();
        assertThat(redis.hasKey("sandbox:xhs:token-app:" + firstToken)).isFalse();
        assertThat(tokens.authenticate(secondToken)).contains(Long.toString(appId));
        assertThat(tokens.authenticate(otherToken)).contains(Long.toString(otherAppId));
        assertThat(redis.getExpire(key, TimeUnit.SECONDS))
                .isBetween(second.path("access_token_expires_in").asLong() - 5,
                        second.path("access_token_expires_in").asLong());

        ResponseEntity<JsonNode> invalid = post("""
                {"app_id":"%d","secret":"test-secret","auth_code":"test-code","refresh_token":"test-refresh"}
                """.formatted(appId));
        assertThat(invalid.getStatusCode()).isEqualTo(HttpStatus.BAD_REQUEST);
        assertThat(invalid.getBody().path("success").asBoolean(true)).isFalse();
        assertThat(redis.opsForValue().get(key)).isEqualTo(secondToken);
    }

    /** 验证 OpenAPI 仅发布令牌 POST 路由，并正确描述请求与响应结构。 */
    @Test
    void documentsOnePostAndTheActualResponse() {
        ResponseEntity<JsonNode> docs = http.getForEntity("/v3/api-docs", JsonNode.class);
        assertThat(docs.getStatusCode()).isEqualTo(HttpStatus.OK);
        JsonNode paths = docs.getBody().path("paths");
        assertThat(paths.size()).isEqualTo(1);
        JsonNode post = paths.path(PATH).path("post");
        assertThat(post.path("requestBody").path("content").has("application/json")).isTrue();
        assertThat(post.path("responses").path("200").path("content").has("application/json")).isTrue();
        JsonNode schemas = docs.getBody().path("components").path("schemas");
        assertThat(schemas.path("XhsTokenRequest").path("properties").path("app_id").path("anyOf").size())
                .isEqualTo(2);
        assertThat(schemas.path("TokenData").path("properties").has("access_token")).isTrue();
    }

    /** 验证签发响应成功且禁止缓存，检查令牌和有效期后返回数据节点。 */
    private JsonNode issue(String body) {
        ResponseEntity<JsonNode> response = post(body);
        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getHeaders().getCacheControl()).contains("no-store");
        assertThat(response.getBody().path("success").asBoolean()).isTrue();
        JsonNode data = response.getBody().path("data");
        assertThat(data.path("access_token").asText()).isNotBlank();
        assertThat(data.path("refresh_token").asText()).isNotBlank();
        assertThat(data.path("access_token_expires_in").asLong()).isGreaterThan(60);
        assertThat(data.path("refresh_token_expires_in").asLong()).isGreaterThan(60);
        return data;
    }

    /** 向令牌路由发送 JSON 并返回完整 HTTP 响应。 */
    private ResponseEntity<JsonNode> post(String body) {
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        return http.postForEntity(PATH, new HttpEntity<>(body, headers), JsonNode.class);
    }
}
