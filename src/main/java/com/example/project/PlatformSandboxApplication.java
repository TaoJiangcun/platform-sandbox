package com.example.project;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class PlatformSandboxApplication {
    /** 使用命令行参数启动沙箱应用。 */
    public static void main(String[] args) {
        SpringApplication.run(PlatformSandboxApplication.class, args);
    }
}
