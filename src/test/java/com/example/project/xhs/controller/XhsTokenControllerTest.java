package com.example.project.xhs.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.example.project.xhs.model.dto.XhsTokenRequest;
import com.example.project.xhs.model.dto.XhsTokenResponse;
import com.example.project.xhs.model.dto.XhsTokenResponse.TokenData;
import com.example.project.xhs.service.XhsTokenService;
import com.example.project.xhs.service.XhsTokenService.IssueResult;
import com.example.project.xhs.service.XhsTokenService.IssueStatus;
import com.fasterxml.jackson.databind.node.TextNode;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

class XhsTokenControllerTest {
    /** 验证签发成功返回 HTTP 200 和原始响应体，并设置禁止缓存。 */
    @Test
    void mapsIssuedTokenToHttp200WithoutCaching() {
        XhsTokenService service = mock(XhsTokenService.class);
        XhsTokenController controller = new XhsTokenController(service);
        XhsTokenRequest request = new XhsTokenRequest(TextNode.valueOf("123"), "test-secret", "test-code", null);
        TokenData data = new TokenData("123", "test-token", 7200, "test-refresh", 86400, "user", "seller");
        XhsTokenResponse issued = new XhsTokenResponse(true, null, data);
        when(service.issueToken(request)).thenReturn(new IssueResult(IssueStatus.ISSUED, issued));

        ResponseEntity<XhsTokenResponse> response = controller.issueToken(request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getHeaders().getCacheControl()).isEqualTo("no-store");
        assertThat(response.getBody()).isSameAs(issued);
    }

    /** 验证无效请求和存储不可用分别映射到 HTTP 400 和 503，并保留失败响应体。 */
    @ParameterizedTest
    @CsvSource({"INVALID_REQUEST, BAD_REQUEST", "STORAGE_UNAVAILABLE, SERVICE_UNAVAILABLE"})
    void mapsIssuanceFailures(IssueStatus issueStatus, HttpStatus httpStatus) {
        XhsTokenService service = mock(XhsTokenService.class);
        XhsTokenController controller = new XhsTokenController(service);
        XhsTokenRequest request = new XhsTokenRequest(TextNode.valueOf("123"), "test-secret", "test-code", null);
        XhsTokenResponse failure = new XhsTokenResponse(false, "Test failure", null);
        when(service.issueToken(request)).thenReturn(new IssueResult(issueStatus, failure));

        ResponseEntity<XhsTokenResponse> response = controller.issueToken(request);

        assertThat(response.getStatusCode()).isEqualTo(httpStatus);
        assertThat(response.getHeaders().getCacheControl()).isNull();
        assertThat(response.getBody()).isSameAs(failure);
    }
}
