package com.example.project.xhs.model.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.v3.oas.annotations.media.Schema;

@Schema(description = "小红书沙箱转账请求")
public record XhsTransferRequest(
        @JsonProperty("user_id") @Schema(description = "调用方主账户 ID", maxLength = 64) String userId,
        @JsonProperty("from_wallet") @Schema(description = "转出钱包") Wallet fromWallet,
        @JsonProperty("to_wallet") @Schema(description = "转入钱包") Wallet toWallet,
        @JsonProperty("business_no") @Schema(description = "调用方业务单号", maxLength = 64) String businessNo,
        @JsonProperty("request_no") @Schema(description = "调用方范围内的幂等请求单号", maxLength = 64) String requestNo,
        @Schema(description = "划拨金额，单位元，以十进制字符串传输，最多六位小数", example = "100.00") String amount,
        @Schema(description = "是否允许部分转账；沙箱仅支持 false，省略时按 false 处理") Boolean partTransfer) {

    @Schema(description = "通过外部账户 ID 和资金类型定位的钱包资金池")
    public record Wallet(
            @JsonProperty("virtual_seller_id") @Schema(description = "钱包对应的外部账户 ID", maxLength = 64)
            String virtualSellerId,
            @JsonProperty("wallet_type") @Schema(description = "资金类型：0 现金，1 授信，4 赔付返货",
                    allowableValues = {"0", "1", "4"}) Integer walletType) {
    }
}
