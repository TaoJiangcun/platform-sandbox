package com.example.project.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import com.example.project.model.dto.XhsTokenRequest;
import com.example.project.model.dto.XhsTokenResponse;
import com.example.project.service.XhsTokenService.IssueResult;
import com.example.project.service.XhsTokenService.IssueStatus;
import com.fasterxml.jackson.databind.node.TextNode;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.redis.RedisConnectionFailureException;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.ValueOperations;
import org.springframework.data.redis.core.script.RedisScript;

@ExtendWith(MockitoExtension.class)
class XhsTokenServiceTest {
    @Mock
    private StringRedisTemplate redis;

    @Mock
    private ValueOperations<String, String> values;

    @Test
    void rejectsConflictingCredentialsBeforeAccessingRedis() {
        XhsTokenService service = new XhsTokenService(redis);
        XhsTokenRequest request = new XhsTokenRequest(TextNode.valueOf("123"), "test-secret", "code", "refresh");

        IssueResult result = service.issueToken(request);

        assertThat(result.status()).isEqualTo(IssueStatus.INVALID_REQUEST);
        assertThat(result.response().success()).isFalse();
        assertThat(result.response().data()).isNull();
        verifyNoInteractions(redis);
    }

    @Test
    void doesNotReturnATokenWhenRedisWriteFails() {
        when(redis.execute(org.mockito.ArgumentMatchers.<RedisScript<Long>>notNull(),
                anyList(), anyString(), anyString(), anyString(), anyString()))
                .thenThrow(new RedisConnectionFailureException("internal connection detail"));
        XhsTokenService service = new XhsTokenService(redis);
        XhsTokenRequest request = new XhsTokenRequest(TextNode.valueOf(" 123 "), "test-secret", "test-code", null);

        IssueResult result = service.issueToken(request);

        assertThat(result.status()).isEqualTo(IssueStatus.STORAGE_UNAVAILABLE);
        assertThat(result.response()).isEqualTo(new XhsTokenResponse(false, "Token storage unavailable", null));
    }

    @Test
    void rejectsInvalidAccessTokensBeforeAccessingRedis() {
        XhsTokenService service = new XhsTokenService(redis);

        assertThat(service.authenticate(null)).isEmpty();
        assertThat(service.authenticate("   ")).isEmpty();
        assertThat(service.authenticate("x".repeat(129))).isEmpty();
        verifyNoInteractions(redis);
    }

    @Test
    void rejectsTokenIfReverseIndexDoesNotMatchTheCurrentToken() {
        when(redis.opsForValue()).thenReturn(values);
        when(values.get("sandbox:xhs:token-app:old")).thenReturn("123");
        when(values.get("sandbox:xhs:access-token:123")).thenReturn("new");

        assertThat(new XhsTokenService(redis).authenticate("old")).isEmpty();
    }
}
