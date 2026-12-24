package com.example.project.xhs.model.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.v3.oas.annotations.media.Schema;

@JsonInclude(JsonInclude.Include.NON_NULL)
@Schema(description = "Semple 读取的小红书沙箱令牌响应")
public record XhsTokenResponse(
        @Schema(description = "是否成功签发 access token") boolean success,
        @Schema(description = "失败原因，仅失败时返回") String msg,
        @Schema(description = "令牌数据，仅成功时返回") TokenData data) {

    @JsonInclude(JsonInclude.Include.NON_NULL)
    @Schema(description = "签发后的模拟令牌及授权信息")
    public record TokenData(
            @JsonProperty("app_id") @Schema(description = "字符串形式的应用 ID") String appId,
            @JsonProperty("access_token") @Schema(description = "本次签发的 access token") String accessToken,
            @JsonProperty("access_token_expires_in") @Schema(description = "access token 有效期，单位秒")
            long accessTokenExpiresIn,
            @JsonProperty("refresh_token") @Schema(description = "供 Semple 发起刷新请求的模拟值")
            String refreshToken,
            @JsonProperty("refresh_token_expires_in") @Schema(description = "模拟刷新令牌的缓存时长，单位秒")
            long refreshTokenExpiresIn,
            @JsonProperty("user_id") @Schema(description = "模拟用户 ID，仅首次获取时返回") String userId,
            @JsonProperty("virtual_seller_id") @Schema(description = "模拟虚拟商户 ID，仅首次获取时返回")
            String virtualSellerId) {
    }
}
