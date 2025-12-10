// 用于生成 BCrypt 密码哈希的工具类
// 在 Spring Boot 应用中运行此代码来生成正确的密码哈希

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

public class GeneratePasswordHash {
    public static void main(String[] args) {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String password = "123456";
        
        // 生成多个哈希值（BCrypt 每次生成都不同，但都能验证）
        System.out.println("为密码 '123456' 生成的 BCrypt 哈希值：");
        for (int i = 0; i < 5; i++) {
            String hash = encoder.encode(password);
            System.out.println("哈希 " + (i + 1) + ": " + hash);
            
            // 验证
            boolean matches = encoder.matches(password, hash);
            System.out.println("  验证结果: " + matches);
        }
        
        // 验证 SQL 文件中的哈希
        String sqlHash = "$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW";
        boolean sqlMatches = encoder.matches(password, sqlHash);
        System.out.println("\nSQL 文件中的哈希验证结果: " + sqlMatches);
    }
}

