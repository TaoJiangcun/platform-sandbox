package com.example.project.xhs.model.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.v3.oas.annotations.media.Schema;

@Schema(description = "小红书沙箱转账查单请求")
public record XhsTransferQueryRequest(
        @JsonProperty("user_id") @Schema(description = "发起转账的主账户 ID", example = "user-001",
                maxLength = 64, requiredMode = Schema.RequiredMode.REQUIRED) String userId,
        @JsonProperty("virtual_seller_id") @Schema(description = "转入或转出钱包的虚拟卖家 ID", example = "ad-001",
                maxLength = 64, requiredMode = Schema.RequiredMode.REQUIRED) String virtualSellerId,
        @JsonProperty("request_no") @Schema(description = "发起转账时传入的请求单号", example = "biz-001",
                maxLength = 64, requiredMode = Schema.RequiredMode.REQUIRED) String requestNo) {
}
