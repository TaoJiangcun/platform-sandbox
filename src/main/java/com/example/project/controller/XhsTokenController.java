package com.example.project.controller;

import com.example.project.model.dto.XhsTokenRequest;
import com.example.project.model.dto.XhsTokenResponse;
import com.example.project.model.dto.XhsTokenResponse.TokenData;
import com.example.project.service.XhsTokenService;
import com.fasterxml.jackson.databind.JsonNode;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.Duration;
import org.springframework.dao.DataAccessException;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "小红书沙箱授权")
@RestController
public class XhsTokenController {
    private static final String MOCK_REFRESH_TOKEN = "sandbox-xhs-refresh";
    private static final long REFRESH_TOKEN_CACHE_SECONDS = Duration.ofDays(1).toSeconds();

    private final XhsTokenService tokenService;

    public XhsTokenController(XhsTokenService tokenService) {
        this.tokenService = tokenService;
    }

    @Operation(summary = "获取或刷新小红书沙箱令牌",
            description = "首次获取传 auth_code，刷新传 refresh_token。每次成功都会替换该应用的当前 access token。"
                    + "仅接收模拟凭据，不执行真实授权校验。")
    @ApiResponse(responseCode = "200", description = "签发成功", useReturnTypeSchema = true)
    @ApiResponse(responseCode = "400", description = "请求参数不符合要求")
    @ApiResponse(responseCode = "503", description = "暂时无法签发令牌", useReturnTypeSchema = true)
    @PostMapping(path = "/xhs/oauth/token", consumes = MediaType.APPLICATION_JSON_VALUE,
            produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<XhsTokenResponse> issueToken(@RequestBody XhsTokenRequest request) {
        JsonNode appIdValue = request.appId();
        boolean validAppId = appIdValue != null && (appIdValue.isTextual() || appIdValue.isIntegralNumber())
                && StringUtils.hasText(appIdValue.asText());
        boolean initial = StringUtils.hasText(request.authCode());
        boolean refresh = StringUtils.hasText(request.refreshToken());
        if (!validAppId || !StringUtils.hasText(request.secret()) || initial == refresh) {
            return ResponseEntity.badRequest().body(new XhsTokenResponse(false,
                    "app_id must be a nonblank string or integer; secret and exactly one of auth_code or refresh_token are required",
                    null));
        }

        String appId = appIdValue.asText().strip();
        try {
            String token = tokenService.issueToken(appId);
            TokenData data = new TokenData(appId, token, XhsTokenService.ACCESS_TOKEN_TTL.toSeconds(),
                    MOCK_REFRESH_TOKEN, REFRESH_TOKEN_CACHE_SECONDS, initial ? "sandbox-user" : null,
                    initial ? "sandbox-seller" : null);
            return ResponseEntity.ok().cacheControl(CacheControl.noStore())
                    .body(new XhsTokenResponse(true, null, data));
        } catch (DataAccessException unavailable) {
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE)
                    .body(new XhsTokenResponse(false, "Token storage unavailable", null));
        }
    }
}
