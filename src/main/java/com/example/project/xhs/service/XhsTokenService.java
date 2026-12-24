package com.example.project.xhs.service;

import com.example.project.xhs.model.dto.XhsTokenRequest;
import com.example.project.xhs.model.dto.XhsTokenResponse;
import java.util.Optional;

public interface XhsTokenService {
    /** 校验模拟签发请求，并为对应应用签发或刷新访问令牌。 */
    IssueResult issueToken(XhsTokenRequest request);

    /** 仅在令牌是应用当前有效令牌时返回应用 ID。 */
    Optional<String> authenticate(String token);

    enum IssueStatus {
        ISSUED, INVALID_REQUEST, STORAGE_UNAVAILABLE
    }

    record IssueResult(IssueStatus status, XhsTokenResponse response) {
    }
}
