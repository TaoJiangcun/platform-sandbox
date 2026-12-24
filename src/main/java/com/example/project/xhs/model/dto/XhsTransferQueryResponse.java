package com.example.project.xhs.model.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.v3.oas.annotations.media.Schema;

@JsonInclude(JsonInclude.Include.NON_NULL)
@Schema(description = "小红书沙箱转账查单响应")
public record XhsTransferQueryResponse(
        @Schema(description = "是否查到已入账的转账") boolean success,
        @Schema(description = "查询失败时返回业务码 40001", example = "40001") Integer code,
        @Schema(description = "查询失败时返回失败说明") String msg,
        @JsonProperty("request_id") @Schema(description = "查询失败时返回诊断编号") String requestId,
        @Schema(description = "查到转账时返回的处理状态") Data data) {

    @Schema(description = "转账处理状态")
    public record Data(@Schema(description = "SUCCESS 表示已完成双边入账",
            allowableValues = "SUCCESS") String status) {
    }
}
