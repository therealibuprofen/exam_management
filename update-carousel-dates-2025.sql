-- 更新 carousel 表的所有时间字段为2025年6-11月份
-- 包括 created_at, updated_at 和 sub_date（主页显示的日期）

-- 更新 carousel 表的所有时间字段
UPDATE `carousel` SET 
  `created_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `updated_at` = DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY),
  `sub_date` = DATE_FORMAT(DATE_ADD('2025-06-01', INTERVAL FLOOR(RAND() * 183) DAY), '%Y-%m-%d')
WHERE `created_at` IS NOT NULL;

-- 如果需要更精确的控制，可以逐条更新（示例）
-- UPDATE `carousel` SET `sub_date` = '2025-06-15' WHERE `carousel_id` = '202011052042427600592910142020';
-- UPDATE `carousel` SET `sub_date` = '2025-07-20' WHERE `carousel_id` = '202011052043572226693410142020';
-- ... 等等

