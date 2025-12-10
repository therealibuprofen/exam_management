/*
补全考试报名阅览数据
确保考试报名阅览页面能显示完整信息：考试名称、考试地点、考试时间、成绩公布日期、座位号、准考证号
*/

SET FOREIGN_KEY_CHECKS=0;

-- ============================================
-- 1. 检查并补全考试详情数据
-- ============================================
-- 确保所有考试详情都有完整的信息
UPDATE `exam_type_detail` 
SET 
    `exam_location` = CASE 
        WHEN `exam_location` = '' OR `exam_location` IS NULL THEN '待定'
        ELSE `exam_location`
    END,
    `exam_start_time` = CASE 
        WHEN `exam_start_time` = '' OR `exam_start_time` IS NULL THEN '待定'
        ELSE `exam_start_time`
    END,
    `exam_end_time` = CASE 
        WHEN `exam_end_time` = '' OR `exam_end_time` IS NULL THEN '待定'
        ELSE `exam_end_time`
    END,
    `exam_announce` = CASE 
        WHEN `exam_announce` = '' OR `exam_announce` IS NULL THEN '考试结束后一周内公布'
        ELSE `exam_announce`
    END
WHERE `exam_location` = '' OR `exam_location` IS NULL 
   OR `exam_start_time` = '' OR `exam_start_time` IS NULL
   OR `exam_end_time` = '' OR `exam_end_time` IS NULL
   OR `exam_announce` = '' OR `exam_announce` IS NULL;

-- ============================================
-- 2. 补全考试座位数据（exam_location表）
-- ============================================
-- 为所有已报名但还没有座位信息的用户添加座位信息
-- 注意：这里假设座位号格式为 "教学楼-教室-座位号"，准考证号为 examLocationId

-- 为kana用户的CET-4考试补全座位信息（如果还没有）
INSERT IGNORE INTO `exam_location` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_location_id`, `location`, `teacher`, `user_id`, `user_exam_entry_id`) 
SELECT 
    10, NOW(), 'system', NOW(), 'system', 
    ed.`exam_detail_id`, 
    CONCAT('ZK', DATE_FORMAT(NOW(), '%Y%m%d'), LPAD(ue.`id`, 6, '0')) as exam_location_id,
    CONCAT(ed.`exam_location`, '-', LPAD(ue.`id`, 3, '0')) as location,
    'teacher1' as teacher,
    u.`user_id`,
    ue.`user_exam_entry_id`
FROM `user` u
INNER JOIN `user_exam_entry` ue ON u.`user_id` = ue.`user_id`
INNER JOIN `exam_entry` ee ON ue.`exam_entry_id` = ee.`exam_entry_id`
INNER JOIN `exam_type_detail` ed ON ee.`exam_detail_id` = ed.`exam_detail_id`
LEFT JOIN `exam_location` el ON ue.`user_exam_entry_id` = el.`user_exam_entry_id`
WHERE u.`user_name` = 'kana'
  AND el.`id` IS NULL
  AND ee.`exam_entry_id` = '202412091800211234567810082020'
LIMIT 1;

-- 为kana用户的CET-6考试补全座位信息（如果还没有）
INSERT IGNORE INTO `exam_location` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_location_id`, `location`, `teacher`, `user_id`, `user_exam_entry_id`) 
SELECT 
    11, NOW(), 'system', NOW(), 'system', 
    ed.`exam_detail_id`, 
    CONCAT('ZK', DATE_FORMAT(NOW(), '%Y%m%d'), LPAD(ue.`id`, 6, '0')) as exam_location_id,
    CONCAT(ed.`exam_location`, '-', LPAD(ue.`id`, 3, '0')) as location,
    'teacher2' as teacher,
    u.`user_id`,
    ue.`user_exam_entry_id`
FROM `user` u
INNER JOIN `user_exam_entry` ue ON u.`user_id` = ue.`user_id`
INNER JOIN `exam_entry` ee ON ue.`exam_entry_id` = ee.`exam_entry_id`
INNER JOIN `exam_type_detail` ed ON ee.`exam_detail_id` = ed.`exam_detail_id`
LEFT JOIN `exam_location` el ON ue.`user_exam_entry_id` = el.`user_exam_entry_id`
WHERE u.`user_name` = 'kana'
  AND el.`id` IS NULL
  AND ee.`exam_entry_id` = '202412091800212345678910082020'
LIMIT 1;

-- 为kana用户的期末考试补全座位信息（如果还没有）
INSERT IGNORE INTO `exam_location` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_location_id`, `location`, `teacher`, `user_id`, `user_exam_entry_id`) 
SELECT 
    12, NOW(), 'system', NOW(), 'system', 
    ed.`exam_detail_id`, 
    CONCAT('ZK', DATE_FORMAT(NOW(), '%Y%m%d'), LPAD(ue.`id`, 6, '0')) as exam_location_id,
    CONCAT(ed.`exam_location`, '-', LPAD(ue.`id`, 3, '0')) as location,
    'teacher1' as teacher,
    u.`user_id`,
    ue.`user_exam_entry_id`
FROM `user` u
INNER JOIN `user_exam_entry` ue ON u.`user_id` = ue.`user_id`
INNER JOIN `exam_entry` ee ON ue.`exam_entry_id` = ee.`exam_entry_id`
INNER JOIN `exam_type_detail` ed ON ee.`exam_detail_id` = ed.`exam_detail_id`
LEFT JOIN `exam_location` el ON ue.`user_exam_entry_id` = el.`user_exam_entry_id`
WHERE u.`user_name` = 'kana'
  AND el.`id` IS NULL
  AND ee.`exam_entry_id` = '202412091800214567890110082020'
LIMIT 1;

-- ============================================
-- 3. 更新现有座位信息，确保格式规范
-- ============================================
-- 更新座位号格式，使其更清晰（格式：教学楼-教室-座位号）
UPDATE `exam_location` el
INNER JOIN `exam_type_detail` ed ON el.`exam_detail_id` = ed.`exam_detail_id`
SET 
    el.`location` = CASE 
        WHEN el.`location` NOT LIKE CONCAT(ed.`exam_location`, '%') 
        THEN CONCAT(ed.`exam_location`, '-', el.`location`)
        ELSE el.`location`
    END,
    el.`exam_location_id` = CASE 
        WHEN el.`exam_location_id` IS NULL OR el.`exam_location_id` = ''
        THEN CONCAT('ZK', DATE_FORMAT(el.`created_at`, '%Y%m%d'), LPAD(el.`id`, 6, '0'))
        ELSE el.`exam_location_id`
    END
WHERE el.`location` IS NOT NULL 
  AND el.`location` != '';

-- ============================================
-- 4. 为所有已报名但缺少座位信息的用户批量添加座位
-- ============================================
-- 为所有已报名但还没有座位信息的用户添加默认座位信息
-- 使用简单的序号作为座位号
INSERT IGNORE INTO `exam_location` (`created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_location_id`, `location`, `teacher`, `user_id`, `user_exam_entry_id`) 
SELECT 
    NOW(), 'system', NOW(), 'system', 
    ed.`exam_detail_id`, 
    CONCAT('ZK', DATE_FORMAT(NOW(), '%Y%m%d'), LPAD(ue.`id`, 6, '0')) as exam_location_id,
    CONCAT(ed.`exam_location`, '-', LPAD(ue.`id` % 100, 3, '0')) as location,
    'teacher1' as teacher,
    ue.`user_id`,
    ue.`user_exam_entry_id`
FROM `user_exam_entry` ue
INNER JOIN `exam_entry` ee ON ue.`exam_entry_id` = ee.`exam_entry_id`
INNER JOIN `exam_type_detail` ed ON ee.`exam_detail_id` = ed.`exam_detail_id`
LEFT JOIN `exam_location` el ON ue.`user_exam_entry_id` = el.`user_exam_entry_id`
WHERE el.`id` IS NULL;

-- ============================================
-- 5. 验证数据完整性
-- ============================================
-- 检查是否有用户报名了但没有座位信息
SELECT 
    u.`user_name`,
    ue.`user_exam_entry_id`,
    ed.`exam_description`,
    ed.`exam_location`,
    ed.`exam_start_time`,
    ed.`exam_end_time`,
    ed.`exam_announce`,
    el.`location` as seat_location,
    el.`exam_location_id` as admission_ticket_id,
    el.`teacher`
FROM `user` u
INNER JOIN `user_exam_entry` ue ON u.`user_id` = ue.`user_id`
INNER JOIN `exam_entry` ee ON ue.`exam_entry_id` = ee.`exam_entry_id`
INNER JOIN `exam_type_detail` ed ON ee.`exam_detail_id` = ed.`exam_detail_id`
LEFT JOIN `exam_location` el ON ue.`user_exam_entry_id` = el.`user_exam_entry_id`
WHERE u.`user_name` = 'kana'
ORDER BY ed.`exam_start_time`;

SET FOREIGN_KEY_CHECKS=1;

-- ============================================
-- 数据说明
-- ============================================
-- 1. 补全了考试详情中的空字段（考试地点、时间、成绩公布日期）
-- 2. 为所有已报名但缺少座位信息的用户添加了座位信息
-- 3. 规范了座位号格式：教学楼-教室-座位号
-- 4. 规范了准考证号格式：ZK + 日期 + 序号
-- 5. 最后提供了验证查询，可以检查数据是否完整
--
-- 注意：
-- - 如果某些用户还没有报名，需要先执行 exam-data.sql 创建报名记录
-- - 座位号会根据报名顺序自动分配
-- - 准考证号格式：ZK + 8位日期 + 6位序号

