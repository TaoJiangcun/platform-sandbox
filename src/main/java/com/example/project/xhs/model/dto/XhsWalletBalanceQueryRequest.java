package com.example.project.xhs.model.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.v3.oas.annotations.media.ArraySchema;
import io.swagger.v3.oas.annotations.media.Schema;
import java.util.List;

@Schema(description = "小红书沙箱账户与钱包余额查询请求")
public record XhsWalletBalanceQueryRequest(
        @JsonProperty("user_id") @Schema(description = "调用方主账户 ID", example = "user-001",
                maxLength = 64, requiredMode = Schema.RequiredMode.REQUIRED) String userId,
        @JsonProperty("virtual_seller_id_list")
        @ArraySchema(arraySchema = @Schema(description = "待查询钱包的虚拟卖家 ID 列表",
                requiredMode = Schema.RequiredMode.REQUIRED), minItems = 1,
                schema = @Schema(description = "虚拟卖家 ID", example = "ad-001", maxLength = 64))
        List<String> virtualSellerIds) {
}
