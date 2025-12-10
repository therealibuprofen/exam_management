package us.sep.common.controller;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

/**
 * 临时测试控制器 - 用于生成密码哈希
 * 注意：生产环境应删除此控制器
 */
@RestController
@RequestMapping("/test")
public class PasswordTestController {

    @GetMapping("/generate-password-hash")
    public Map<String, Object> generatePasswordHash(@RequestParam(defaultValue = "123456") String password) {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String hash = encoder.encode(password);
        
        // 验证生成的哈希
        boolean matches = encoder.matches(password, hash);
        
        Map<String, Object> result = new HashMap<>();
        result.put("password", password);
        result.put("hash", hash);
        result.put("matches", matches);
        result.put("sql", "UPDATE `user` SET `password` = '" + hash + "' WHERE `user_name` = 'YOUR_USERNAME';");
        
        return result;
    }
}

