package com.example.project.service;

import com.example.project.model.dto.XhsTokenRequest;
import com.example.project.model.dto.XhsTokenResponse;
import com.example.project.model.dto.XhsTokenResponse.TokenData;
import com.fasterxml.jackson.databind.JsonNode;
import java.time.Duration;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.dao.DataAccessException;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.script.DefaultRedisScript;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
public class XhsTokenService {
    private static final Duration ACCESS_TOKEN_TTL = Duration.ofHours(2);
    private static final String KEY_PREFIX = "sandbox:xhs:access-token:";
    private static final String APP_BY_TOKEN_PREFIX = "sandbox:xhs:token-app:";
    private static final DefaultRedisScript<Long> REPLACE_TOKEN = new DefaultRedisScript<>("""
            local old = redis.call('GET', KEYS[1])
            redis.call('SET', KEYS[2], ARGV[2], 'EX', ARGV[3])
            redis.call('SET', KEYS[1], ARGV[1], 'EX', ARGV[3])
            if old and old ~= ARGV[1] then
                redis.call('DEL', ARGV[4] .. old)
            end
            return 1
            """, Long.class);
    private static final String MOCK_REFRESH_TOKEN = "sandbox-xhs-refresh";
    private static final long REFRESH_TOKEN_CACHE_SECONDS = Duration.ofDays(1).toSeconds();
    private static final String INVALID_REQUEST_MESSAGE = "app_id must be a nonblank string or integer; "
            + "secret and exactly one of auth_code or refresh_token are required";

    private final StringRedisTemplate redis;

    public XhsTokenService(StringRedisTemplate redis) {
        this.redis = redis;
    }

    public IssueResult issueToken(XhsTokenRequest request) {
        return validateAndNormalize(request)
                .map(this::issueValidatedToken)
                .orElseGet(this::invalidRequest);
    }

    public Optional<String> authenticate(String token) {
        if (!isValidAccessToken(token)) {
            return Optional.empty();
        }
        return findCurrentTokenApp(token);
    }

    private Optional<ValidatedIssueRequest> validateAndNormalize(XhsTokenRequest request) {
        JsonNode appId = request.appId();
        boolean initial = StringUtils.hasText(request.authCode());
        boolean refresh = StringUtils.hasText(request.refreshToken());
        if (appId == null || !(appId.isTextual() || appId.isIntegralNumber())
                || !StringUtils.hasText(appId.asText()) || !StringUtils.hasText(request.secret())
                || initial == refresh) {
            return Optional.empty();
        }
        return Optional.of(new ValidatedIssueRequest(appId.asText().strip(), initial));
    }

    private IssueResult issueValidatedToken(ValidatedIssueRequest request) {
        try {
            String token = replaceAccessToken(request.appId());
            return issued(request, token);
        } catch (DataAccessException unavailable) {
            return failed(IssueStatus.STORAGE_UNAVAILABLE, "Token storage unavailable");
        }
    }

    private boolean isValidAccessToken(String token) {
        return StringUtils.hasText(token) && token.length() <= 128;
    }

    private String replaceAccessToken(String appId) {
        String token = "sandbox-xhs-" + UUID.randomUUID();
        Long written = redis.execute(REPLACE_TOKEN, List.of(KEY_PREFIX + appId, APP_BY_TOKEN_PREFIX + token),
                token, appId, Long.toString(ACCESS_TOKEN_TTL.toSeconds()), APP_BY_TOKEN_PREFIX);
        if (!Long.valueOf(1).equals(written)) {
            throw new DataAccessResourceFailureException("Token was not stored");
        }
        return token;
    }

    private Optional<String> findCurrentTokenApp(String token) {
        var values = redis.opsForValue();
        String appId = values.get(APP_BY_TOKEN_PREFIX + token);
        if (appId != null && token.equals(values.get(KEY_PREFIX + appId))) {
            return Optional.of(appId);
        }
        return Optional.empty();
    }

    private IssueResult issued(ValidatedIssueRequest request, String token) {
        TokenData data = new TokenData(request.appId(), token, ACCESS_TOKEN_TTL.toSeconds(),
                MOCK_REFRESH_TOKEN, REFRESH_TOKEN_CACHE_SECONDS, request.initial() ? "sandbox-user" : null,
                request.initial() ? "sandbox-seller" : null);
        return new IssueResult(IssueStatus.ISSUED, new XhsTokenResponse(true, null, data));
    }

    private IssueResult invalidRequest() {
        return failed(IssueStatus.INVALID_REQUEST, INVALID_REQUEST_MESSAGE);
    }

    private IssueResult failed(IssueStatus status, String message) {
        return new IssueResult(status, new XhsTokenResponse(false, message, null));
    }

    private record ValidatedIssueRequest(String appId, boolean initial) {
    }

    public enum IssueStatus {
        ISSUED, INVALID_REQUEST, STORAGE_UNAVAILABLE
    }

    public record IssueResult(IssueStatus status, XhsTokenResponse response) {
    }
}
