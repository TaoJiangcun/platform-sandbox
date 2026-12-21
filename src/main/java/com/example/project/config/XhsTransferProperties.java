package com.example.project.config;

import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("sandbox.xhs.transfer")
public record XhsTransferProperties(Map<String, String> appUsers, Map<String, Set<String>> refundSellers) {
    public XhsTransferProperties {
        appUsers = appUsers == null ? Map.of() : Map.copyOf(appUsers);
        refundSellers = refundSellers == null ? Map.of() : refundSellers.entrySet().stream()
                .collect(Collectors.toUnmodifiableMap(Map.Entry::getKey, entry -> Set.copyOf(entry.getValue())));
    }
}
