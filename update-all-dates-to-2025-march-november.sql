-- 更新所有表的时间字段为2025年3-11月份之间
-- 使用随机日期在2025-03-01到2025-11-30之间（共275天）

-- ============================================
-- 1. 更新所有表的 created_at 和 updated_at 字段
-- ============================================

-- 更新 carousel 表（包括sub_date字段，这是主页显示的日期）
UPDATE `carousel` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `sub_date` = DATE_FORMAT(DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY), '%Y-%m-%d')
WHERE `created_at` IS NOT NULL;

-- 更新 channel 表
UPDATE `channel` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 exam_entry 表
UPDATE `exam_entry` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 exam_entry_record 表
UPDATE `exam_entry_record` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 exam_location 表
UPDATE `exam_location` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 exam_record 表（包括考试时间字段）
UPDATE `exam_record` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `exam_start_time` = DATE_FORMAT(DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 8) HOUR, '%Y-%m-%d %H:%i'),
  `exam_end_time` = DATE_FORMAT(DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL (FLOOR(RAND() * 8) + 2) HOUR, '%Y-%m-%d %H:%i')
WHERE `created_at` IS NOT NULL;

-- 更新 exam_score 表
UPDATE `exam_score` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 exam_type 表
UPDATE `exam_type` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 exam_type_detail 表（包括考试时间字段）
-- 先更新考试时间
UPDATE `exam_type_detail` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `exam_start_time` = DATE_FORMAT(DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 8) HOUR, '%Y-%m-%d %H:%i'),
  `exam_end_time` = DATE_FORMAT(DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL (FLOOR(RAND() * 8) + 2) HOUR, '%Y-%m-%d %H:%i')
WHERE `created_at` IS NOT NULL;

-- 再更新成绩发布时间（exam_announce，基于考试开始时间，考试结束后14-21天）
UPDATE `exam_type_detail` SET 
  `exam_announce` = DATE_FORMAT(DATE_ADD(STR_TO_DATE(`exam_start_time`, '%Y-%m-%d %H:%i'), INTERVAL (FLOOR(RAND() * 7) + 14) DAY), '%Y-%m-%d %H:%i')
WHERE `exam_start_time` IS NOT NULL AND `exam_start_time` != '';

-- 更新 image 表
UPDATE `image` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 log 表
UPDATE `log` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 major 表
UPDATE `major` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 message 表
UPDATE `message` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 user 表
UPDATE `user` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 user_exam_entry 表
UPDATE `user_exam_entry` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 user_exam_entry_record 表
UPDATE `user_exam_entry_record` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 user_info 表
UPDATE `user_info` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 user_role 表
UPDATE `user_role` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- 更新 user_sub 表
UPDATE `user_sub` SET 
  `created_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND,
  `updated_at` = DATE_ADD('2025-03-01', INTERVAL FLOOR(RAND() * 275) DAY) + INTERVAL FLOOR(RAND() * 86400) SECOND
WHERE `created_at` IS NOT NULL;

-- ============================================
-- 2. 确保 exam_type_detail 表的 exam_end_time 晚于 exam_start_time
-- ============================================
UPDATE `exam_type_detail` SET 
  `exam_end_time` = DATE_FORMAT(DATE_ADD(STR_TO_DATE(`exam_start_time`, '%Y-%m-%d %H:%i'), INTERVAL (FLOOR(RAND() * 3) + 2) HOUR), '%Y-%m-%d %H:%i')
WHERE STR_TO_DATE(`exam_end_time`, '%Y-%m-%d %H:%i') <= STR_TO_DATE(`exam_start_time`, '%Y-%m-%d %H:%i');

-- ============================================
-- 3. 确保 exam_record 表的 exam_end_time 晚于 exam_start_time
-- ============================================
UPDATE `exam_record` SET 
  `exam_end_time` = DATE_FORMAT(DATE_ADD(STR_TO_DATE(`exam_start_time`, '%Y-%m-%d %H:%i'), INTERVAL (FLOOR(RAND() * 3) + 2) HOUR), '%Y-%m-%d %H:%i')
WHERE STR_TO_DATE(`exam_end_time`, '%Y-%m-%d %H:%i') <= STR_TO_DATE(`exam_start_time`, '%Y-%m-%d %H:%i');

