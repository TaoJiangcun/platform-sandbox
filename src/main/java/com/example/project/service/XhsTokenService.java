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

    /** 使用 Redis 保存和查询沙箱访问令牌。 */
    public XhsTokenService(StringRedisTemplate redis) {
        this.redis = redis;
    }

    /** 校验模拟签发请求，并为对应应用签发或刷新访问令牌。 */
    public IssueResult issueToken(XhsTokenRequest request) {
        return validateAndNormalize(request)
                .map(this::issueValidatedToken)
                .orElseGet(this::invalidRequest);
    }

    /** 仅在令牌是应用当前有效令牌时返回应用 ID。 */
    public Optional<String> authenticate(String token) {
        if (!isValidAccessToken(token)) {
            return Optional.empty();
        }
        return findCurrentTokenApp(token);
    }

    /** 规范化字符串或整数应用 ID，并要求密钥非空、两种模拟凭据恰好提供一种。 */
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

    /** 替换当前令牌，并在 Redis 写入失败时返回存储不可用结果。 */
    private IssueResult issueValidatedToken(ValidatedIssueRequest request) {
        try {
            String token = replaceAccessToken(request.appId());
            return issued(request, token);
        } catch (DataAccessException unavailable) {
            return failed(IssueStatus.STORAGE_UNAVAILABLE, "Token storage unavailable");
        }
    }

    /** 在访问 Redis 前检查令牌是否非空白且未超过长度限制。 */
    private boolean isValidAccessToken(String token) {
        return StringUtils.hasText(token) && token.length() <= 128;
    }

    /** 原子写入新令牌及其反向索引，并移除旧令牌的反向索引。 */
    private String replaceAccessToken(String appId) {
        String token = "sandbox-xhs-" + UUID.randomUUID();
        Long written = redis.execute(REPLACE_TOKEN, List.of(KEY_PREFIX + appId, APP_BY_TOKEN_PREFIX + token),
                token, appId, Long.toString(ACCESS_TOKEN_TTL.toSeconds()), APP_BY_TOKEN_PREFIX);
        if (!Long.valueOf(1).equals(written)) {
            throw new DataAccessResourceFailureException("Token was not stored");
        }
        return token;
    }

    /** 根据反向索引定位应用，并核对该应用记录的当前令牌。 */
    private Optional<String> findCurrentTokenApp(String token) {
        var values = redis.opsForValue();
        String appId = values.get(APP_BY_TOKEN_PREFIX + token);
        if (appId != null && token.equals(values.get(KEY_PREFIX + appId))) {
            return Optional.of(appId);
        }
        return Optional.empty();
    }

    /** 构建签发成功结果，仅在首次签发时附带模拟用户和卖家标识。 */
    private IssueResult issued(ValidatedIssueRequest request, String token) {
        TokenData data = new TokenData(request.appId(), token, ACCESS_TOKEN_TTL.toSeconds(),
                MOCK_REFRESH_TOKEN, REFRESH_TOKEN_CACHE_SECONDS, request.initial() ? "sandbox-user" : null,
                request.initial() ? "sandbox-seller" : null);
        return new IssueResult(IssueStatus.ISSUED, new XhsTokenResponse(true, null, data));
    }

    /** 构建包含参数要求说明的无效请求结果。 */
    private IssueResult invalidRequest() {
        return failed(IssueStatus.INVALID_REQUEST, INVALID_REQUEST_MESSAGE);
    }

    /** 封装签发失败状态和说明，不返回令牌数据。 */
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
