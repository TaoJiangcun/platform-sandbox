package com.example.project.xhs.model.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.v3.oas.annotations.media.Schema;
import java.util.List;

@JsonInclude(JsonInclude.Include.NON_NULL)
@Schema(description = "小红书沙箱账户与钱包余额查询响应")
public record XhsWalletBalanceQueryResponse(
        @Schema(description = "查询是否成功") boolean success,
        @Schema(description = "查询失败时返回业务码 40001", example = "40001") Integer code,
        @Schema(description = "查询失败时返回的说明", example = "查询失败") String msg,
        @JsonProperty("request_id") @Schema(description = "查询失败时返回的诊断编号") String requestId,
        @Schema(description = "查询成功时返回的钱包余额数据") Data data) {

    @Schema(description = "已匹配的可查询钱包")
    public record Data(@JsonProperty("wallet_balance_list")
            @Schema(description = "钱包列表，未匹配到可查询钱包时为空") List<WalletBalance> walletBalances) {
    }

    @Schema(description = "单个钱包的余额信息")
    public record WalletBalance(
            @JsonProperty("virtual_seller_id") @Schema(description = "钱包的虚拟卖家 ID", example = "ad-001")
            String virtualSellerId,
            @JsonProperty("balance_list") @Schema(description = "现金、授信和赔付返货的余额明细")
            List<FundBalance> balances) {
    }

    @Schema(description = "单种资金类型的余额")
    public record FundBalance(
            @JsonProperty("wallet_type") @Schema(description = "资金类型：0 现金、1 授信、4 赔付返货",
                    allowableValues = {"0", "1", "4"}) int walletType,
            @JsonProperty("available_balance") @Schema(description = "以元为单位的可用余额字符串，未开通为 0.00",
                    example = "100.00") String availableBalance) {
    }
}
