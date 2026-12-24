package com.example.project.xhs.model.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;
import io.swagger.v3.oas.annotations.media.Schema;

@JsonInclude(JsonInclude.Include.NON_NULL)
@Schema(description = "小红书沙箱转账结果")
public record XhsTransferResponse(
        @Schema(description = "是否已完成划拨") boolean success,
        @Schema(description = "业务结果码：0 成功，其余表示拒绝或处理失败") int code,
        @Schema(description = "失败说明，仅失败时返回") String msg,
        @JsonProperty("request_id") @Schema(description = "本次响应的诊断编号") String requestId,
        @Schema(description = "已提交的转账数据，仅成功时返回") Data data) {

    @Schema(description = "转账结果数据")
    public record Data(
            @JsonProperty("transfer_no") @Schema(description = "沙箱转账单号") String transferNo,
            @JsonProperty("apply_amount") @Schema(description = "申请金额，单位元，十进制字符串") String applyAmount,
            @JsonProperty("actual_amount") @Schema(description = "实划金额，单位元，十进制字符串") String actualAmount) {
    }
}
