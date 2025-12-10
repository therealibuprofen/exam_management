-- 最终修复密码的 SQL 脚本
-- 使用 Spring Boot 应用生成的 BCrypt 哈希值

-- 方法1：使用应用运行时生成的哈希值
-- 首先需要在应用中运行 GeneratePasswordHash 来生成新的哈希值
-- 然后将生成的哈希值替换到下面的 UPDATE 语句中

-- 临时方案：先删除旧用户，让系统重新创建（适用于 kana 用户）
-- 注意：这会删除用户的所有数据，包括角色关联

-- 删除 kana 用户（如果存在）
DELETE FROM `user_role` WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` = 'kana');
DELETE FROM `user` WHERE `user_name` = 'kana';

-- 删除 teacher1 用户（如果存在）
DELETE FROM `user_role` WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` = 'teacher1');
DELETE FROM `user` WHERE `user_name` = 'teacher1';

-- 删除 teacher2 用户（如果存在）
DELETE FROM `user_role` WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` = 'teacher2');
DELETE FROM `user` WHERE `user_name` = 'teacher2';

-- 重启应用后，系统会自动创建 kana 用户（通过 InitService）
-- 然后需要通过 API 创建 teacher1 和 teacher2

-- ============================================
-- 方法2：手动更新密码（如果知道正确的哈希值）
-- ============================================
-- 注意：需要先运行应用中的密码生成工具来获取正确的哈希值
-- 然后将下面的 'YOUR_BCRYPT_HASH_HERE' 替换为实际生成的哈希值

-- UPDATE `user` 
-- SET `password` = 'YOUR_BCRYPT_HASH_HERE',
--     `enabled` = 1
-- WHERE `user_name` IN ('kana', 'teacher1', 'teacher2');

-- ============================================
-- 方法3：使用注册接口创建新用户（推荐）
-- ============================================
-- 1. 先登录 kana 账户（如果系统自动创建成功）
-- 2. 使用 POST /api/users/manager 接口创建管理者账户
-- 3. 使用 POST /api/users/sign-up 接口创建普通用户

