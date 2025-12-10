-- 添加通用专业班级数据
-- 如果数据库中已有这些数据，使用 INSERT IGNORE 避免重复

-- 为常见的专业添加通用班级（专业一班、专业二班、专业三班）
-- 注意：需要根据实际的专业数据调整 major 和 discipline 字段

-- 示例：为"软件工程"专业添加三个班级
INSERT IGNORE INTO `major` (`created_at`, `created_by`, `updated_at`, `updated_by`, `class_name`, `class_number`, `discipline`, `major`)
VALUES 
(NOW(), 'system', NOW(), 'system', '专业一班', '40', '软件工程', '计算机'),
(NOW(), 'system', NOW(), 'system', '专业二班', '40', '软件工程', '计算机'),
(NOW(), 'system', NOW(), 'system', '专业三班', '40', '软件工程', '计算机');

-- 为"计算机科学与技术"专业添加三个班级
INSERT IGNORE INTO `major` (`created_at`, `created_by`, `updated_at`, `updated_by`, `class_name`, `class_number`, `discipline`, `major`)
VALUES 
(NOW(), 'system', NOW(), 'system', '专业一班', '40', '计算机科学与技术', '计算机'),
(NOW(), 'system', NOW(), 'system', '专业二班', '40', '计算机科学与技术', '计算机'),
(NOW(), 'system', NOW(), 'system', '专业三班', '40', '计算机科学与技术', '计算机');

-- 为其他常见专业添加通用班级（根据实际需要调整）
-- 财经管理
INSERT IGNORE INTO `major` (`created_at`, `created_by`, `updated_at`, `updated_by`, `class_name`, `class_number`, `discipline`, `major`)
VALUES 
(NOW(), 'system', NOW(), 'system', '专业一班', '40', '财经管理', '财政'),
(NOW(), 'system', NOW(), 'system', '专业二班', '40', '财经管理', '财政'),
(NOW(), 'system', NOW(), 'system', '专业三班', '40', '财经管理', '财政');

-- 英语专业
INSERT IGNORE INTO `major` (`created_at`, `created_by`, `updated_at`, `updated_by`, `class_name`, `class_number`, `discipline`, `major`)
VALUES 
(NOW(), 'system', NOW(), 'system', '专业一班', '40', '英语专业', '英语系'),
(NOW(), 'system', NOW(), 'system', '专业二班', '40', '英语专业', '英语系'),
(NOW(), 'system', NOW(), 'system', '专业三班', '40', '英语专业', '英语系');

