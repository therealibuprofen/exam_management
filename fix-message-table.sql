-- 修复 message 表结构，添加缺失的 if_publish 列

-- 检查表结构
DESCRIBE `message`;

-- 添加 if_publish 列（如果不存在）
ALTER TABLE `message` 
ADD COLUMN `if_publish` TINYINT(1) NOT NULL DEFAULT 0 
AFTER `publisher`;

-- 如果列已存在但类型不对，可以先删除再添加
-- ALTER TABLE `message` DROP COLUMN `if_publish`;
-- ALTER TABLE `message` ADD COLUMN `if_publish` TINYINT(1) NOT NULL DEFAULT 0 AFTER `publisher`;

-- 为现有数据设置默认值（0 = 未发布，1 = 已发布）
UPDATE `message` SET `if_publish` = 0 WHERE `if_publish` IS NULL;

-- 验证表结构
DESCRIBE `message`;

-- 查看现有数据
SELECT id, publisher, content, channel, if_publish FROM `message` LIMIT 10;

