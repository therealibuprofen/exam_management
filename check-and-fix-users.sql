-- 检查并修复用户登录问题的 SQL 脚本

-- 1. 检查用户是否存在及其状态
SELECT 
    u.id,
    u.user_name,
    u.enabled,
    u.password,
    COUNT(ur.id) as role_count
FROM `user` u
LEFT JOIN `user_role` ur ON u.id = ur.user_id
WHERE u.user_name IN ('kana', 'teacher1', 'teacher2')
GROUP BY u.id, u.user_name, u.enabled, u.password;

-- 2. 检查角色是否存在
SELECT id, name, description FROM `role` WHERE name IN ('ADMIN', 'MANAGER', 'USER');

-- 3. 检查用户角色关联
SELECT 
    u.user_name,
    r.name as role_name,
    ur.id as user_role_id
FROM `user` u
JOIN `user_role` ur ON u.id = ur.user_id
JOIN `role` r ON ur.role_id = r.id
WHERE u.user_name IN ('kana', 'teacher1', 'teacher2')
ORDER BY u.user_name, r.name;

-- 4. 如果上面的查询显示用户没有角色，执行以下修复：

-- 确保角色存在（如果不存在则创建）
INSERT INTO `role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `name`, `description`)
SELECT NOW(), 'system', NOW(), 'system', 'USER', '用户'
WHERE NOT EXISTS (SELECT 1 FROM `role` WHERE name = 'USER');

INSERT INTO `role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `name`, `description`)
SELECT NOW(), 'system', NOW(), 'system', 'MANAGER', '管理者'
WHERE NOT EXISTS (SELECT 1 FROM `role` WHERE name = 'MANAGER');

INSERT INTO `role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `name`, `description`)
SELECT NOW(), 'system', NOW(), 'system', 'ADMIN', '管理员'
WHERE NOT EXISTS (SELECT 1 FROM `role` WHERE name = 'ADMIN');

-- 5. 更新密码（使用正确的 BCrypt 哈希）
-- 注意：这个哈希值是通过 BCryptPasswordEncoder 生成的，对应密码 "123456"
UPDATE `user` 
SET `password` = '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW',
    `enabled` = 1
WHERE `user_name` IN ('kana', 'teacher1', 'teacher2');

-- 6. 确保用户角色关联（删除旧的，添加新的）
-- 删除 kana 的所有角色
DELETE FROM `user_role` 
WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` = 'kana');

-- 为 kana 添加 ADMIN 角色
INSERT INTO `user_role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `role_id`, `user_id`)
SELECT NOW(), 'system', NOW(), 'system', r.id, u.id
FROM `user` u, `role` r
WHERE u.user_name = 'kana' AND r.name = 'ADMIN';

-- 删除 teacher1 的所有角色
DELETE FROM `user_role` 
WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` = 'teacher1');

-- 为 teacher1 添加 MANAGER 和 USER 角色
INSERT INTO `user_role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `role_id`, `user_id`)
SELECT NOW(), 'system', NOW(), 'system', r.id, u.id
FROM `user` u, `role` r
WHERE u.user_name = 'teacher1' AND r.name IN ('MANAGER', 'USER');

-- 删除 teacher2 的所有角色
DELETE FROM `user_role` 
WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` = 'teacher2');

-- 为 teacher2 添加 MANAGER 角色
INSERT INTO `user_role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `role_id`, `user_id`)
SELECT NOW(), 'system', NOW(), 'system', r.id, u.id
FROM `user` u, `role` r
WHERE u.user_name = 'teacher2' AND r.name = 'MANAGER';

-- 7. 最终验证
SELECT 
    u.user_name,
    u.enabled,
    u.email,
    GROUP_CONCAT(r.name) as roles
FROM `user` u
LEFT JOIN `user_role` ur ON u.id = ur.user_id
LEFT JOIN `role` r ON ur.role_id = r.id
WHERE u.user_name IN ('kana', 'teacher1', 'teacher2')
GROUP BY u.id, u.user_name, u.enabled, u.email
ORDER BY u.user_name;

