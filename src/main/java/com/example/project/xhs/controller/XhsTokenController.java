package com.example.project.xhs.controller;

import com.example.project.xhs.model.dto.XhsTokenRequest;
import com.example.project.xhs.model.dto.XhsTokenResponse;
import com.example.project.xhs.service.XhsTokenService;
import com.example.project.xhs.service.XhsTokenService.IssueResult;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "小红书沙箱授权")
@RestController
public class XhsTokenController {
    private final XhsTokenService tokenService;

    /** 使用令牌服务处理签发和刷新请求。 */
    public XhsTokenController(XhsTokenService tokenService) {
        this.tokenService = tokenService;
    }

    /** 接收首次签发或刷新请求，并将服务结果转换为 HTTP 响应。 */
    @Operation(summary = "获取或刷新小红书沙箱令牌",
            description = "首次获取传 auth_code，刷新传 refresh_token。每次成功都会替换该应用的当前 access token。"
                    + "仅接收模拟凭据，不执行真实授权校验。")
    @ApiResponse(responseCode = "200", description = "签发成功", useReturnTypeSchema = true)
    @ApiResponse(responseCode = "400", description = "请求参数不符合要求")
    @ApiResponse(responseCode = "503", description = "暂时无法签发令牌", useReturnTypeSchema = true)
    @PostMapping(path = "/xhs/oauth/token", consumes = MediaType.APPLICATION_JSON_VALUE,
            produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<XhsTokenResponse> issueToken(@RequestBody XhsTokenRequest request) {
        return toHttpResponse(tokenService.issueToken(request));
    }

    /** 映射签发状态为 HTTP 状态码，并禁止缓存成功响应。 */
    private ResponseEntity<XhsTokenResponse> toHttpResponse(IssueResult result) {
        return switch (result.status()) {
            case ISSUED -> ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(result.response());
            case INVALID_REQUEST -> ResponseEntity.badRequest().body(result.response());
            case STORAGE_UNAVAILABLE -> ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).body(result.response());
        };
    }
}
