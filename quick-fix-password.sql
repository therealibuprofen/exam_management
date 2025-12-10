-- 快速修复密码的 SQL 脚本
-- 注意：需要先访问 http://localhost:8080/test/generate-password-hash 获取新的哈希值

-- 步骤1：访问 http://localhost:8080/test/generate-password-hash?password=123456
-- 步骤2：复制返回的 hash 值
-- 步骤3：将下面的 'YOUR_HASH_HERE' 替换为实际的哈希值

-- 更新所有用户的密码
UPDATE `user` 
SET `password` = 'YOUR_HASH_HERE',
    `enabled` = 1
WHERE `user_name` IN ('kana', 'teacher1', 'teacher2', 'admin');

-- 或者，如果上面的哈希值仍然不工作，可以删除用户让系统重新创建
-- 删除 kana 用户（系统会自动重新创建）
DELETE FROM `user_role` WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` = 'kana');
DELETE FROM `user` WHERE `user_name` = 'kana';

-- 删除其他测试用户
DELETE FROM `user_role` WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` IN ('teacher1', 'teacher2'));
DELETE FROM `user` WHERE `user_name` IN ('teacher1', 'teacher2');

-- 重启应用后，kana 用户会被自动创建（密码从配置文件读取）
-- 然后可以通过注册接口创建其他用户

