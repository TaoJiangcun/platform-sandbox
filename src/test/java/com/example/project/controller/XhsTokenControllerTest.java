package com.example.project.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.example.project.model.dto.XhsTokenRequest;
import com.example.project.model.dto.XhsTokenResponse;
import com.example.project.service.XhsTokenService;
import com.fasterxml.jackson.databind.node.TextNode;
import org.junit.jupiter.api.Test;
import org.springframework.data.redis.RedisConnectionFailureException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

class XhsTokenControllerTest {
    @Test
    void doesNotReturnATokenWhenRedisWriteFails() {
        XhsTokenService service = mock(XhsTokenService.class);
        when(service.issueToken("123")).thenThrow(new RedisConnectionFailureException("internal connection detail"));
        XhsTokenController controller = new XhsTokenController(service);
        XhsTokenRequest request = new XhsTokenRequest(TextNode.valueOf("123"), "test-secret", "test-code", null);

        ResponseEntity<XhsTokenResponse> response = controller.issueToken(request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.SERVICE_UNAVAILABLE);
        assertThat(response.getBody()).isEqualTo(new XhsTokenResponse(false, "Token storage unavailable", null));
    }
}
