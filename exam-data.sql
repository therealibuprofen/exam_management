/*
考试管理系统 - 考试相关数据
包含考试类型、考试详情、报名信息、用户报名、座位分配、成绩等完整数据
*/

SET FOREIGN_KEY_CHECKS=0;

-- ============================================
-- 1. 新增考试类型 (exam_type表)
-- ============================================
-- 注意：如果这些考试类型已存在，请跳过或修改ID
-- 使用INSERT IGNORE避免主键冲突
INSERT IGNORE INTO `exam_type` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_limit`, `exam_type_description`, `exam_type_id`, `exam_type_name`) VALUES
(18, NOW(), 'kana', NOW(), 'kana', '本校大一至大四学生', '全国大学英语四级考试', '202412091800001234567810022020', 'CET-4'),
(19, NOW(), 'kana', NOW(), 'kana', '本校大一至大四学生', '全国大学英语六级考试', '202412091800002345678910022020', 'CET-6'),
(20, NOW(), 'kana', NOW(), 'kana', '本校计算机相关专业学生', '全国计算机等级考试二级', '202412091800003456789010022020', 'NCRE-2'),
(21, NOW(), 'kana', NOW(), 'kana', '本校所有学生', '期末考试', '202412091800004567890110022020', 'Final-Exam');

-- ============================================
-- 2. 新增考试详情 (exam_type_detail表)
-- ============================================
-- 使用INSERT IGNORE避免主键冲突
INSERT IGNORE INTO `exam_type_detail` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_announce`, `exam_description`, `exam_detail_id`, `exam_end_time`, `exam_location`, `exam_start_time`, `exam_type_id`) VALUES
-- CET-4 考试详情
(13, NOW(), 'kana', NOW(), 'kana', '考试结束后两周内可在个人中心查询成绩', '2024年12月大学英语四级考试', '202412091800111234567810032020', '2024-12-15 11:20', '明德楼201-205', '2024-12-15 09:00', '202412091800001234567810022020'),
-- CET-6 考试详情
(14, NOW(), 'kana', NOW(), 'kana', '考试结束后两周内可在个人中心查询成绩', '2024年12月大学英语六级考试', '202412091800112345678910032020', '2024-12-15 17:25', '明德楼301-305', '2024-12-15 15:00', '202412091800002345678910022020'),
-- NCRE-2 考试详情
(15, NOW(), 'kana', NOW(), 'kana', '考试结束后一个月内可在个人中心查询成绩', '2024年3月全国计算机等级考试二级', '202412091800113456789010032020', '2024-12-20 12:00', '格致楼101-105', '2024-12-20 09:00', '202412091800003456789010022020'),
-- 期末考试详情
(16, NOW(), 'kana', NOW(), 'kana', '考试结束后一周内可在个人中心查询成绩', '2024-2025学年第一学期期末考试', '202412091800114567890110032020', '2025-01-10 17:00', '各教学楼', '2025-01-10 09:00', '202412091800004567890110022020');

-- ============================================
-- 3. 新增考试报名信息 (exam_entry表)
-- ============================================
-- 使用INSERT IGNORE避免主键冲突
INSERT IGNORE INTO `exam_entry` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `contact`, `exam_detail_id`, `exam_entry_id`, `note`, `number`, `state`, `term`, `version`) VALUES
-- CET-4 报名信息（已开始报名）
(16, NOW(), 'kana', NOW(), 'kana', '教务处：010-12345678', '202412091800111234567810032020', '202412091800211234567810082020', '请携带身份证和学生证参加考试', 200, 'START', '2024-2025-1', 0),
-- CET-6 报名信息（已开始报名）
(17, NOW(), 'kana', NOW(), 'kana', '教务处：010-12345678', '202412091800112345678910032020', '202412091800212345678910082020', '请携带身份证和学生证参加考试', 150, 'START', '2024-2025-1', 0),
-- NCRE-2 报名信息（准备中）
(18, NOW(), 'kana', NOW(), 'kana', '计算机学院：010-87654321', '202412091800113456789010032020', '202412091800213456789010082020', '请提前30分钟到达考场', 100, 'PREPARE', '2024-2025-1', 0),
-- 期末考试报名信息（已开始报名）
(19, NOW(), 'kana', NOW(), 'kana', '教务处：010-12345678', '202412091800114567890110032020', '202412091800214567890110082020', '所有学生必须参加', 500, 'START', '2024-2025-1', 0);

-- ============================================
-- 4. 用户考试报名 (user_exam_entry表)
-- ============================================
-- 注意：需要先确认用户ID，这里使用kana用户
-- 如果kana用户不存在，这些INSERT会失败，请先确保用户存在
INSERT IGNORE INTO `user_exam_entry` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_entry_id`, `user_exam_entry_id`, `user_id`) 
SELECT 
    5, NOW(), 'kana', NOW(), 'kana', '202412091800211234567810082020', '202412091800311234567810122020', `user_id`
FROM `user` 
WHERE `user_name` = 'kana' 
LIMIT 1;

INSERT IGNORE INTO `user_exam_entry` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_entry_id`, `user_exam_entry_id`, `user_id`) 
SELECT 
    6, NOW(), 'kana', NOW(), 'kana', '202412091800212345678910082020', '202412091800312345678910122020', `user_id`
FROM `user` 
WHERE `user_name` = 'kana' 
LIMIT 1;

INSERT IGNORE INTO `user_exam_entry` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_entry_id`, `user_exam_entry_id`, `user_id`) 
SELECT 
    7, NOW(), 'kana', NOW(), 'kana', '202412091800214567890110082020', '202412091800314567890110122020', `user_id`
FROM `user` 
WHERE `user_name` = 'kana' 
LIMIT 1;

-- ============================================
-- 5. 考试座位分配 (exam_location表)
-- ============================================
-- kana的CET-4座位
INSERT IGNORE INTO `exam_location` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_location_id`, `location`, `teacher`, `user_id`, `user_exam_entry_id`) 
SELECT 
    4, NOW(), 'kana', NOW(), 'kana', '202412091800111234567810032020', '202412091800411234567810112020', '明德楼201-15', 'teacher1', 
    u.`user_id`, ue.`user_exam_entry_id`
FROM `user` u
INNER JOIN `user_exam_entry` ue ON u.`user_id` = ue.`user_id` AND ue.`exam_entry_id` = '202412091800211234567810082020'
WHERE u.`user_name` = 'kana'
LIMIT 1;

-- kana的CET-6座位
INSERT IGNORE INTO `exam_location` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_location_id`, `location`, `teacher`, `user_id`, `user_exam_entry_id`) 
SELECT 
    5, NOW(), 'kana', NOW(), 'kana', '202412091800112345678910032020', '202412091800412345678910112020', '明德楼301-20', 'teacher2', 
    u.`user_id`, ue.`user_exam_entry_id`
FROM `user` u
INNER JOIN `user_exam_entry` ue ON u.`user_id` = ue.`user_id` AND ue.`exam_entry_id` = '202412091800212345678910082020'
WHERE u.`user_name` = 'kana'
LIMIT 1;

-- kana的期末考试座位
INSERT IGNORE INTO `exam_location` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_location_id`, `location`, `teacher`, `user_id`, `user_exam_entry_id`) 
SELECT 
    6, NOW(), 'kana', NOW(), 'kana', '202412091800114567890110032020', '202412091800414567890110112020', '格致楼201-25', 'teacher1', 
    u.`user_id`, ue.`user_exam_entry_id`
FROM `user` u
INNER JOIN `user_exam_entry` ue ON u.`user_id` = ue.`user_id` AND ue.`exam_entry_id` = '202412091800214567890110082020'
WHERE u.`user_name` = 'kana'
LIMIT 1;

-- ============================================
-- 6. 用户考试记录 (user_exam_entry_record表)
-- ============================================
-- kana的CET-4考试记录（已参加）
INSERT IGNORE INTO `user_exam_entry_record` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_entry_id`, `if_attend`, `user_exam_entry_record_id`, `user_id`) 
SELECT 
    5, NOW(), 'kana', NOW(), 'kana', '202412091800211234567810082020', b'1', '202412091800511234567810132020', `user_id`
FROM `user` 
WHERE `user_name` = 'kana' 
LIMIT 1;

-- kana的CET-6考试记录（已参加）
INSERT IGNORE INTO `user_exam_entry_record` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_entry_id`, `if_attend`, `user_exam_entry_record_id`, `user_id`) 
SELECT 
    6, NOW(), 'kana', NOW(), 'kana', '202412091800212345678910082020', b'1', '202412091800512345678910132020', `user_id`
FROM `user` 
WHERE `user_name` = 'kana' 
LIMIT 1;

-- ============================================
-- 7. 考试成绩 (exam_score表)
-- ============================================
-- kana的CET-4成绩
INSERT IGNORE INTO `exam_score` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_score`, `exam_score_id`, `stu_no`, `user_id`) 
SELECT 
    5, NOW(), 'kana', NOW(), 'kana', '202412091800111234567810032020', '425', '202412091800611234567810072020', 
    COALESCE(ui.`stu_no`, 'KANA001'), u.`user_id`
FROM `user` u
LEFT JOIN `user_info` ui ON u.`user_id` = ui.`user_id`
WHERE u.`user_name` = 'kana' 
LIMIT 1;

-- kana的CET-6成绩
INSERT IGNORE INTO `exam_score` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_score`, `exam_score_id`, `stu_no`, `user_id`) 
SELECT 
    6, NOW(), 'kana', NOW(), 'kana', '202412091800112345678910032020', '480', '202412091800612345678910072020', 
    COALESCE(ui.`stu_no`, 'KANA001'), u.`user_id`
FROM `user` u
LEFT JOIN `user_info` ui ON u.`user_id` = ui.`user_id`
WHERE u.`user_name` = 'kana' 
LIMIT 1;

-- ============================================
-- 8. 考试报名记录 (exam_entry_record表)
-- ============================================
INSERT IGNORE INTO `exam_entry_record` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_entry_id`, `exam_entry_record_id`, `note`, `state`, `exam_detail_id`) VALUES
-- CET-4报名记录
(5, NOW(), 'kana', NOW(), 'kana', '202412091800211234567810082020', '202412091800711234567810092020', '考试报名开始', 'START', '202412091800111234567810032020'),
-- CET-6报名记录
(6, NOW(), 'kana', NOW(), 'kana', '202412091800212345678910082020', '202412091800712345678910092020', '考试报名开始', 'START', '202412091800112345678910032020'),
-- 期末考试报名记录
(7, NOW(), 'kana', NOW(), 'kana', '202412091800214567890110082020', '202412091800714567890110092020', '考试报名开始', 'START', '202412091800114567890110032020');

-- ============================================
-- 9. 频道订阅 (channel表) - 为新的考试类型创建频道
-- ============================================
INSERT IGNORE INTO `channel` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel`, `channel_id`, `exam_type_id`) VALUES
(16, NOW(), 'kana', NOW(), 'kana', 'CET-4', '202412091800811234567810052020', '202412091800001234567810022020'),
(17, NOW(), 'kana', NOW(), 'kana', 'CET-6', '202412091800812345678910052020', '202412091800002345678910022020'),
(18, NOW(), 'kana', NOW(), 'kana', 'NCRE-2', '202412091800813456789010052020', '202412091800003456789010022020'),
(19, NOW(), 'kana', NOW(), 'kana', '期末考试', '202412091800814567890110052020', '202412091800004567890110022020');

SET FOREIGN_KEY_CHECKS=1;

-- ============================================
-- 数据说明
-- ============================================
-- 1. 新增了4个考试类型：
--    - CET-4（大学英语四级）
--    - CET-6（大学英语六级）
--    - NCRE-2（计算机等级考试二级）
--    - Final-Exam（期末考试）
--
-- 2. 为每个考试类型创建了考试详情，包含：
--    - 考试时间
--    - 考试地点
--    - 成绩发布时间
--
-- 3. 创建了考试报名信息，其中：
--    - CET-4、CET-6、期末考试状态为START（可报名）
--    - NCRE-2状态为PREPARE（准备中）
--
-- 4. 为kana用户创建了报名记录、座位分配、考试记录和成绩
--
-- 5. 创建了对应的频道，方便用户订阅
--
-- 注意：
-- - 如果导入时出现主键冲突，请先检查相关表是否已有数据
-- - 如果kana用户不存在，请先创建用户
-- - 部分SQL使用了子查询，确保相关用户和记录已存在
-- - 可以根据实际情况调整考试时间、地点等信息

