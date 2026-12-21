package com.example.project.service;

import java.time.Duration;
import java.util.UUID;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Service;

@Service
public class XhsTokenService {
    public static final Duration ACCESS_TOKEN_TTL = Duration.ofHours(2);
    private static final String KEY_PREFIX = "sandbox:xhs:access-token:";

    private final StringRedisTemplate redis;

    public XhsTokenService(StringRedisTemplate redis) {
        this.redis = redis;
    }

    public String issueToken(String appId) {
        String token = "sandbox-xhs-" + UUID.randomUUID();
        redis.opsForValue().set(KEY_PREFIX + appId, token, ACCESS_TOKEN_TTL);
        return token;
    }
}
