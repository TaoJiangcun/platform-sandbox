package com.example.project.xhs.service;

import com.example.project.xhs.model.dto.XhsTransferQueryResponse;
import com.example.project.xhs.model.dto.XhsTransferResponse;
import com.example.project.xhs.model.dto.XhsWalletBalanceQueryResponse;

public interface XhsTransferService {
    /** 先验证令牌，再解析请求并核对权限，最后在事务中处理划拨。 */
    XhsTransferResponse transfer(String token, byte[] body);

    /** 验证调用方后，通过转账流水查询已入账的转账单。 */
    XhsTransferQueryResponse queryTransfer(String token, byte[] body);

    /** 验证调用方后，批量读取其可查询钱包的各类资金余额。 */
    XhsWalletBalanceQueryResponse queryWalletBalance(String token, byte[] body);
}
