import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

public class test-password {
    public static void main(String[] args) {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        
        // 生成新的密码哈希
        String password = "123456";
        String hash = encoder.encode(password);
        System.out.println("新生成的 BCrypt 哈希: " + hash);
        
        // 验证 SQL 文件中的哈希
        String sqlHash = "$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW";
        boolean matches = encoder.matches(password, sqlHash);
        System.out.println("SQL 哈希验证结果: " + matches);
        
        // 验证新生成的哈希
        boolean matchesNew = encoder.matches(password, hash);
        System.out.println("新哈希验证结果: " + matchesNew);
    }
}

