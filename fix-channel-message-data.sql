/*
补全考试信息通知和查看考试频道数据
包括：频道数据、用户订阅数据、已发布的消息数据
*/

SET FOREIGN_KEY_CHECKS=0;

-- ============================================
-- 1. 确保频道数据完整（channel表）
-- ============================================
-- 为所有考试类型创建对应的频道（如果还没有）
INSERT IGNORE INTO `channel` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel`, `channel_id`, `exam_type_id`) 
SELECT 
    NULL, NOW(), 'system', NOW(), 'system', 
    et.`exam_type_name` as channel,
    CONCAT('20241209', LPAD(et.`id`, 8, '0'), '1005', DATE_FORMAT(NOW(), '%Y')) as channel_id,
    et.`exam_type_id`
FROM `exam_type` et
LEFT JOIN `channel` c ON et.`exam_type_id` = c.`exam_type_id`
WHERE c.`id` IS NULL;

-- ============================================
-- 2. 为用户订阅频道（user_sub表）
-- ============================================
-- 为kana用户订阅所有频道（如果还没有订阅）
INSERT IGNORE INTO `user_sub` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel_id`, `user_channel_id`, `user_id`) 
SELECT 
    NULL, NOW(), 'system', NOW(), 'system', 
    c.`channel_id`,
    CONCAT('20241209', LPAD(c.`id`, 8, '0'), '1006', DATE_FORMAT(NOW(), '%Y')) as user_channel_id,
    u.`user_id`
FROM `user` u
CROSS JOIN `channel` c
LEFT JOIN `user_sub` us ON u.`user_id` = us.`user_id` AND c.`channel_id` = us.`channel_id`
WHERE u.`user_name` = 'kana'
  AND us.`id` IS NULL;

-- 为其他用户（teacher1, teacher2）也订阅一些常用频道
INSERT IGNORE INTO `user_sub` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel_id`, `user_channel_id`, `user_id`) 
SELECT 
    NULL, NOW(), 'system', NOW(), 'system', 
    c.`channel_id`,
    CONCAT('20241209', LPAD(c.`id` + u.`id`, 8, '0'), '1006', DATE_FORMAT(NOW(), '%Y')) as user_channel_id,
    u.`user_id`
FROM `user` u
CROSS JOIN `channel` c
LEFT JOIN `user_sub` us ON u.`user_id` = us.`user_id` AND c.`channel_id` = us.`channel_id`
WHERE u.`user_name` IN ('teacher1', 'teacher2')
  AND c.`channel` IN ('CET', 'CET-4', 'CET-6', 'NCRE', 'NCRE-2', '期末考试')
  AND us.`id` IS NULL;

-- ============================================
-- 3. 创建已发布的消息数据（message表）
-- ============================================
-- 为每个频道创建一些已发布的消息（ifPublish = 1）

-- CET-4频道消息
INSERT IGNORE INTO `message` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel`, `content`, `exam_description`, `exam_type_id`, `publisher`, `if_publish`) 
SELECT 
    NULL, NOW(), 'kana', NOW(), 'kana', 
    'CET-4',
    '2024年12月大学英语四级考试即将开始报名，请同学们提前做好准备。考试时间为2024年12月15日上午9:00-11:20，考试地点为明德楼201-205。',
    '2024年12月大学英语四级考试',
    et.`exam_type_id`,
    'kana',
    1
FROM `exam_type` et
LEFT JOIN `message` m ON et.`exam_type_id` = m.`exam_type_id` AND m.`channel` = 'CET-4' AND m.`if_publish` = 1
WHERE et.`exam_type_name` = 'CET-4'
  AND m.`id` IS NULL
LIMIT 1;

-- CET-6频道消息
INSERT IGNORE INTO `message` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel`, `content`, `exam_description`, `exam_type_id`, `publisher`, `if_publish`) 
SELECT 
    NULL, NOW(), 'kana', NOW(), 'kana', 
    'CET-6',
    '2024年12月大学英语六级考试即将开始报名，请同学们提前做好准备。考试时间为2024年12月15日下午15:00-17:25，考试地点为明德楼301-305。',
    '2024年12月大学英语六级考试',
    et.`exam_type_id`,
    'kana',
    1
FROM `exam_type` et
LEFT JOIN `message` m ON et.`exam_type_id` = m.`exam_type_id` AND m.`channel` = 'CET-6' AND m.`if_publish` = 1
WHERE et.`exam_type_name` = 'CET-6'
  AND m.`id` IS NULL
LIMIT 1;

-- NCRE-2频道消息
INSERT IGNORE INTO `message` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel`, `content`, `exam_description`, `exam_type_id`, `publisher`, `if_publish`) 
SELECT 
    NULL, NOW(), 'kana', NOW(), 'kana', 
    'NCRE-2',
    '2024年3月全国计算机等级考试二级即将开始报名，请计算机相关专业的同学关注。考试时间为2024年12月20日上午9:00-12:00，考试地点为格致楼101-105。',
    '2024年3月全国计算机等级考试二级',
    et.`exam_type_id`,
    'kana',
    1
FROM `exam_type` et
LEFT JOIN `message` m ON et.`exam_type_id` = m.`exam_type_id` AND m.`channel` = 'NCRE-2' AND m.`if_publish` = 1
WHERE et.`exam_type_name` = 'NCRE-2'
  AND m.`id` IS NULL
LIMIT 1;

-- 期末考试频道消息
INSERT IGNORE INTO `message` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel`, `content`, `exam_description`, `exam_type_id`, `publisher`, `if_publish`) 
SELECT 
    NULL, NOW(), 'kana', NOW(), 'kana', 
    '期末考试',
    '2024-2025学年第一学期期末考试安排已发布，请所有学生查看考试安排并做好复习准备。考试时间为2025年1月10日，具体考场安排请查看个人中心。',
    '2024-2025学年第一学期期末考试',
    et.`exam_type_id`,
    'kana',
    1
FROM `exam_type` et
LEFT JOIN `message` m ON et.`exam_type_id` = m.`exam_type_id` AND m.`channel` = '期末考试' AND m.`if_publish` = 1
WHERE et.`exam_type_name` = 'Final-Exam'
  AND m.`id` IS NULL
LIMIT 1;

-- CET频道消息（通用英语四六级频道）
INSERT IGNORE INTO `message` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel`, `content`, `exam_description`, `exam_type_id`, `publisher`, `if_publish`) 
SELECT 
    NULL, NOW(), 'kana', NOW(), 'kana', 
    'CET',
    '英语四六级考试报名即将开始，请同学们关注报名时间，提前准备好相关材料。',
    '英语四六级考试',
    et.`exam_type_id`,
    'kana',
    1
FROM `exam_type` et
LEFT JOIN `message` m ON et.`exam_type_id` = m.`exam_type_id` AND m.`channel` = 'CET' AND m.`if_publish` = 1
WHERE et.`exam_type_name` = 'CET'
  AND m.`id` IS NULL
LIMIT 1;

-- NCRE频道消息（通用计算机等级考试频道）
INSERT IGNORE INTO `message` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel`, `content`, `exam_description`, `exam_type_id`, `publisher`, `if_publish`) 
SELECT 
    NULL, NOW(), 'kana', NOW(), 'kana', 
    'NCRE',
    '全国计算机等级考试报名通知：请计算机相关专业的同学关注考试报名时间，提前做好准备。',
    '计算机等级考试',
    et.`exam_type_id`,
    'kana',
    1
FROM `exam_type` et
LEFT JOIN `message` m ON et.`exam_type_id` = m.`exam_type_id` AND m.`channel` = 'NCRE' AND m.`if_publish` = 1
WHERE et.`exam_type_name` = 'NCRE'
  AND m.`id` IS NULL
LIMIT 1;

-- ============================================
-- 4. 确保现有消息已发布（更新if_publish字段）
-- ============================================
-- 将现有消息标记为已发布（如果还没有）
UPDATE `message` 
SET `if_publish` = 1
WHERE `if_publish` = 0 OR `if_publish` IS NULL;

-- ============================================
-- 5. 验证数据完整性
-- ============================================
-- 检查频道数据
SELECT 
    c.`channel` as 频道名称,
    c.`channel_id` as 频道ID,
    et.`exam_type_name` as 考试类型,
    COUNT(DISTINCT us.`user_id`) as 订阅人数,
    COUNT(DISTINCT CASE WHEN m.`if_publish` = 1 THEN m.`id` END) as 已发布消息数
FROM `channel` c
LEFT JOIN `exam_type` et ON c.`exam_type_id` = et.`exam_type_id`
LEFT JOIN `user_sub` us ON c.`channel_id` = us.`channel_id`
LEFT JOIN `message` m ON c.`channel` = m.`channel`
GROUP BY c.`channel`, c.`channel_id`, et.`exam_type_name`
ORDER BY c.`channel`;

-- 检查用户订阅情况
SELECT 
    u.`user_name` as 用户名,
    COUNT(DISTINCT us.`channel_id`) as 订阅频道数,
    GROUP_CONCAT(c.`channel` SEPARATOR ', ') as 订阅的频道
FROM `user` u
LEFT JOIN `user_sub` us ON u.`user_id` = us.`user_id`
LEFT JOIN `channel` c ON us.`channel_id` = c.`channel_id`
WHERE u.`user_name` IN ('kana', 'teacher1', 'teacher2')
GROUP BY u.`user_name`;

-- 检查已发布的消息
SELECT 
    m.`channel` as 频道,
    m.`exam_description` as 考试描述,
    m.`publisher` as 发布人,
    m.`if_publish` as 是否发布,
    LEFT(m.`content`, 50) as 消息内容预览
FROM `message` m
WHERE m.`if_publish` = 1
ORDER BY m.`channel`, m.`created_at` DESC;

SET FOREIGN_KEY_CHECKS=1;

-- ============================================
-- 数据说明
-- ============================================
-- 1. 为所有考试类型创建了对应的频道（如果还没有）
-- 2. 为kana用户订阅了所有频道
-- 3. 为teacher1和teacher2订阅了常用频道
-- 4. 为每个频道创建了已发布的消息（ifPublish = 1）
-- 5. 将现有消息标记为已发布
--
-- 注意：
-- - 频道名称需要与message表中的channel字段匹配
-- - 消息的ifPublish字段必须为1才能在前端显示
-- - 用户需要订阅频道才能在"考试信息通知"页面看到相关考试

