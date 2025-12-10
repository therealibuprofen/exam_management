-- 更新所有表的时间字段为2025年6-11月份之间
-- 使用随机日期在2025-06-01到2025-11-30之间

-- 更新 carousel 表（包括sub_date字段，这是主页显示的日期）
UPDATE `carousel` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `sub_date` = DATE_FORMAT(DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY), '%Y-%m-%d')
WHERE `created_at` IS NOT NULL;

-- 更新 channel 表
UPDATE `channel` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 exam_entry 表
UPDATE `exam_entry` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 exam_location 表
UPDATE `exam_location` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 exam_record 表
UPDATE `exam_record` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 exam_score 表
UPDATE `exam_score` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 exam_type 表
UPDATE `exam_type` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 exam_type_detail 表
UPDATE `exam_type_detail` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 image 表
UPDATE `image` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 log 表
UPDATE `log` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 major 表
UPDATE `major` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 message 表
UPDATE `message` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 user 表
UPDATE `user` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 user_exam_entry 表
UPDATE `user_exam_entry` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 user_exam_entry_record 表
UPDATE `user_exam_entry_record` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 user_info 表
UPDATE `user_info` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 user_role 表
UPDATE `user_role` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

-- 更新 user_sub 表
UPDATE `user_sub` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY)
WHERE `created_at` IS NOT NULL;

