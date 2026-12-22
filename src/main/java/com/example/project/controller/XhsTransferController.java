package com.example.project.controller;

import com.example.project.model.dto.XhsTransferRequest;
import com.example.project.model.dto.XhsTransferResponse;
import com.example.project.service.XhsTransferService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.context.annotation.Profile;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "小红书沙箱转账")
@RestController
@Profile("mysql")
public class XhsTransferController {
    private final XhsTransferService transferService;

    /** 使用转账服务处理钱包充值和退款请求。 */
    public XhsTransferController(XhsTransferService transferService) {
        this.transferService = transferService;
    }

    /** 将令牌和原始请求体交给转账服务，由响应体表示业务结果。 */
    @Operation(summary = "发起小红书钱包转账",
            description = "充值从主账户自己的钱包划出；退款仅可从已授权的广告子账户划回主账户自己的钱包。"
                    + "同一主账户重试同一个请求单号时，原参数返回原转账结果。",
            requestBody = @io.swagger.v3.oas.annotations.parameters.RequestBody(required = true,
                    content = @Content(mediaType = MediaType.APPLICATION_JSON_VALUE,
                            schema = @Schema(implementation = XhsTransferRequest.class))))
    @ApiResponse(responseCode = "200", description = "通过 success 和 code 区分已完成转账与拒绝原因",
            useReturnTypeSchema = true)
    @PostMapping(path = "/xhs/transfer", consumes = MediaType.APPLICATION_JSON_VALUE,
            produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<XhsTransferResponse> transfer(
            @Parameter(description = "沙箱签发的 access token", required = true)
            @RequestHeader(value = "access-token", required = false) String token,
            @RequestBody(required = false) byte[] rawBody) {
        // Keep the raw body so authentication runs before JSON parsing.
        return ResponseEntity.ok(transferService.transfer(token, rawBody));
    }
}
