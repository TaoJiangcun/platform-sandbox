package com.example.project.xhs.config;

import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("sandbox.xhs.transfer")
public record XhsTransferProperties(Map<String, String> appUsers, Map<String, Set<String>> refundSellers) {
    /** 将缺省授权映射设为空，并对映射和退款卖家集合创建不可变副本。 */
    public XhsTransferProperties {
        appUsers = appUsers == null ? Map.of() : Map.copyOf(appUsers);
        refundSellers = refundSellers == null ? Map.of() : refundSellers.entrySet().stream()
                .collect(Collectors.toUnmodifiableMap(Map.Entry::getKey, entry -> Set.copyOf(entry.getValue())));
    }
}
