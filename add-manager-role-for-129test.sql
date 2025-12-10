-- 为 129test 账户添加 MANAGER 角色（老师角色）
-- 如果账户不存在，请先注册账户

-- 1. 检查账户是否存在
SELECT 
    u.id,
    u.user_name,
    u.enabled,
    GROUP_CONCAT(r.name) as current_roles
FROM `user` u
LEFT JOIN `user_role` ur ON u.id = ur.user_id
LEFT JOIN `role` r ON ur.role_id = r.id
WHERE u.user_name = '129test'
GROUP BY u.id, u.user_name, u.enabled;

-- 2. 确保 MANAGER 角色存在
INSERT INTO `role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `name`, `description`)
SELECT NOW(), 'system', NOW(), 'system', 'MANAGER', '管理者'
WHERE NOT EXISTS (SELECT 1 FROM `role` WHERE name = 'MANAGER');

-- 3. 删除 129test 账户的现有 MANAGER 角色关联（如果存在，避免重复）
DELETE FROM `user_role` 
WHERE `user_id` IN (SELECT id FROM `user` WHERE `user_name` = '129test')
  AND `role_id` IN (SELECT id FROM `role` WHERE `name` = 'MANAGER');

-- 4. 为 129test 账户添加 MANAGER 角色
INSERT INTO `user_role` (`created_at`, `created_by`, `updated_at`, `updated_by`, `role_id`, `user_id`)
SELECT NOW(), 'system', NOW(), 'system', r.id, u.id
FROM `user` u, `role` r
WHERE u.user_name = '129test' AND r.name = 'MANAGER'
  AND NOT EXISTS (
    SELECT 1 FROM `user_role` ur 
    WHERE ur.user_id = u.id AND ur.role_id = r.id
  );

-- 5. 验证结果
SELECT 
    u.user_name,
    u.enabled,
    GROUP_CONCAT(r.name ORDER BY r.name) as roles
FROM `user` u
LEFT JOIN `user_role` ur ON u.id = ur.user_id
LEFT JOIN `role` r ON ur.role_id = r.id
WHERE u.user_name = '129test'
GROUP BY u.id, u.user_name, u.enabled;

