-- 修复用户密码的 SQL 脚本
-- 使用 BCrypt 加密的密码 "123456"
-- BCrypt hash: $2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW

-- 更新 kana 用户密码
UPDATE `user` SET `password` = '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW' 
WHERE `user_name` = 'kana';

-- 更新 teacher1 用户密码
UPDATE `user` SET `password` = '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW' 
WHERE `user_name` = 'teacher1';

-- 更新 teacher2 用户密码
UPDATE `user` SET `password` = '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW' 
WHERE `user_name` = 'teacher2';

-- 确保用户已启用
UPDATE `user` SET `enabled` = 1 
WHERE `user_name` IN ('kana', 'teacher1', 'teacher2');

-- 检查用户角色关联（确保 user_role 表中有正确的关联）
-- 如果 kana 用户没有 ADMIN 角色，需要添加
INSERT INTO `user_role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `role_id`, `user_id`)
SELECT NOW(), 'system', NOW(), 'system', r.id, u.id
FROM `user` u, `role` r
WHERE u.user_name = 'kana' AND r.name = 'ADMIN'
AND NOT EXISTS (
    SELECT 1 FROM `user_role` ur 
    WHERE ur.user_id = u.id AND ur.role_id = r.id
);

-- 如果 teacher1 用户没有 MANAGER 角色，需要添加
INSERT INTO `user_role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `role_id`, `user_id`)
SELECT NOW(), 'system', NOW(), 'system', r.id, u.id
FROM `user` u, `role` r
WHERE u.user_name = 'teacher1' AND r.name = 'MANAGER'
AND NOT EXISTS (
    SELECT 1 FROM `user_role` ur 
    WHERE ur.user_id = u.id AND ur.role_id = r.id
);

-- 如果 teacher2 用户没有 MANAGER 角色，需要添加
INSERT INTO `user_role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `role_id`, `user_id`)
SELECT NOW(), 'system', NOW(), 'system', r.id, u.id
FROM `user` u, `role` r
WHERE u.user_name = 'teacher2' AND r.name = 'MANAGER'
AND NOT EXISTS (
    SELECT 1 FROM `user_role` ur 
    WHERE ur.user_id = u.id AND ur.role_id = r.id
);

-- 验证查询：检查用户和角色
SELECT u.user_name, u.enabled, r.name as role_name
FROM `user` u
LEFT JOIN `user_role` ur ON u.id = ur.user_id
LEFT JOIN `role` r ON ur.role_id = r.id
WHERE u.user_name IN ('kana', 'teacher1', 'teacher2')
ORDER BY u.user_name, r.name;

