package com.example.project.xhs.model.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.databind.JsonNode;
import io.swagger.v3.oas.annotations.media.Schema;

@Schema(description = "小红书沙箱首次获取或刷新 access token 的请求")
public record XhsTokenRequest(
        @JsonProperty("app_id")
        @Schema(description = "应用 ID，接受字符串或整数", anyOf = {String.class, Long.class},
                requiredMode = Schema.RequiredMode.REQUIRED)
        JsonNode appId,
        @Schema(description = "联调用的模拟应用密钥", accessMode = Schema.AccessMode.WRITE_ONLY,
                requiredMode = Schema.RequiredMode.REQUIRED)
        String secret,
        @JsonProperty("auth_code")
        @Schema(description = "首次获取时传入的模拟授权码，与 refresh_token 二选一",
                accessMode = Schema.AccessMode.WRITE_ONLY)
        String authCode,
        @JsonProperty("refresh_token")
        @Schema(description = "刷新时传入的模拟刷新令牌，与 auth_code 二选一",
                accessMode = Schema.AccessMode.WRITE_ONLY)
        String refreshToken) {
}
