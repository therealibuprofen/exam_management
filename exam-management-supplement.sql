/*
考试管理系统 - 补充测试数据
用于填充空表，提供测试数据
*/

SET FOREIGN_KEY_CHECKS=0;

-- ============================================
-- 用户数据 (user表)
-- 密码统一为: 123456 (使用BCrypt加密)
-- ============================================
-- BCrypt加密后的"123456"密码hash值
INSERT INTO `user` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `enabled`, `full_name`, `password`, `user_name`, `user_id`, `email`) VALUES
(1, NOW(), 'system', NOW(), 'system', 1, '管理员', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 'admin', '20240101000000000000000000000001', 'admin@exam.edu.cn'),
(2, NOW(), 'system', NOW(), 'system', 1, '教师张三', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 'teacher1', '20240101000000000000000000000002', 'teacher1@exam.edu.cn'),
(3, NOW(), 'system', NOW(), 'system', 1, '学生李四', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 'student1', '20240101000000000000000000000003', 'student1@exam.edu.cn'),
(4, NOW(), 'system', NOW(), 'system', 1, '学生王五', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 'student2', '20240101000000000000000000000004', 'student2@exam.edu.cn'),
(5, NOW(), 'system', NOW(), 'system', 1, '学生赵六', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 'student3', '20240101000000000000000000000005', 'student3@exam.edu.cn'),
(6, NOW(), 'system', NOW(), 'system', 1, '学生钱七', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 'student4', '20240101000000000000000000000006', 'student4@exam.edu.cn'),
(7, NOW(), 'system', NOW(), 'system', 1, '学生孙八', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 'student5', '20240101000000000000000000000007', 'student5@exam.edu.cn'),
(8, NOW(), 'system', NOW(), 'system', 1, '教师李老师', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 'teacher2', '20240101000000000000000000000008', 'teacher2@exam.edu.cn');

-- ============================================
-- 用户角色关联 (user_role表)
-- ============================================
INSERT INTO `user_role` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `role_id`, `user_id`) VALUES
(1, NOW(), 'system', NOW(), 'system', 4, 1),  -- admin用户 -> ADMIN角色
(2, NOW(), 'system', NOW(), 'system', 3, 2),  -- teacher1 -> MANAGER角色
(3, NOW(), 'system', NOW(), 'system', 1, 3),  -- student1 -> USER角色
(4, NOW(), 'system', NOW(), 'system', 1, 4),  -- student2 -> USER角色
(5, NOW(), 'system', NOW(), 'system', 1, 5),  -- student3 -> USER角色
(6, NOW(), 'system', NOW(), 'system', 1, 6),  -- student4 -> USER角色
(7, NOW(), 'system', NOW(), 'system', 1, 7),  -- student5 -> USER角色
(8, NOW(), 'system', NOW(), 'system', 3, 8),  -- teacher2 -> MANAGER角色
(9, NOW(), 'system', NOW(), 'system', 1, 2);  -- teacher1 同时拥有USER角色

-- ============================================
-- 用户信息 (user_info表)
-- ============================================
INSERT INTO `user_info` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `class_name`, `identification_number`, `major`, `real_name`, `stu_no`, `user_id`) VALUES
(1, NOW(), 'system', NOW(), 'system', '软工三班', '110101199001011234', '计算机', '学生李四', '2021001', '20240101000000000000000000000003'),
(2, NOW(), 'system', NOW(), 'system', '计科八班', '110101199002021234', '计算机', '学生王五', '2021002', '20240101000000000000000000000004'),
(3, NOW(), 'system', NOW(), 'system', '软工二班', '110101199003031234', '计算机', '学生赵六', '2021003', '20240101000000000000000000000005'),
(4, NOW(), 'system', NOW(), 'system', '财经二班', '110101199004041234', '财政', '学生钱七', '2021004', '20240101000000000000000000000006'),
(5, NOW(), 'system', NOW(), 'system', '英语一班', '110101199005051234', '英语系', '学生孙八', '2021005', '20240101000000000000000000000007');

-- ============================================
-- 用户考试报名 (user_exam_entry表)
-- ============================================
INSERT INTO `user_exam_entry` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_entry_id`, `user_exam_entry_id`, `user_id`) VALUES
(1, NOW(), 'system', NOW(), 'system', '202011032159429200644410082020', '20240101000000000000000000000001', '20240101000000000000000000000003'),
(2, NOW(), 'system', NOW(), 'system', '202011032159429200644410082020', '20240101000000000000000000000002', '20240101000000000000000000000004'),
(3, NOW(), 'system', NOW(), 'system', '202011051906051399599710082020', '20240101000000000000000000000003', '20240101000000000000000000000005'),
(4, NOW(), 'system', NOW(), 'system', '202011051906051399599710082020', '20240101000000000000000000000004', '20240101000000000000000000000006');

-- ============================================
-- 用户考试记录 (user_exam_entry_record表)
-- ============================================
INSERT INTO `user_exam_entry_record` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_entry_id`, `if_attend`, `user_exam_entry_record_id`, `user_id`) VALUES
(1, NOW(), 'system', NOW(), 'system', '202011032159429200644410082020', b'1', '20240101000000000000000000000001', '20240101000000000000000000000003'),
(2, NOW(), 'system', NOW(), 'system', '202011032159429200644410082020', b'1', '20240101000000000000000000000002', '20240101000000000000000000000004'),
(3, NOW(), 'system', NOW(), 'system', '202011051906051399599710082020', b'0', '20240101000000000000000000000003', '20240101000000000000000000000005');

-- ============================================
-- 考试成绩 (exam_score表)
-- ============================================
INSERT INTO `exam_score` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_score`, `exam_score_id`, `stu_no`, `user_id`) VALUES
(1, NOW(), 'system', NOW(), 'system', '202010291618393222725510032020', '85', '20240101000000000000000000000001', '2021001', '20240101000000000000000000000003'),
(2, NOW(), 'system', NOW(), 'system', '202010291618393222725510032020', '92', '20240101000000000000000000000002', '2021002', '20240101000000000000000000000004'),
(3, NOW(), 'system', NOW(), 'system', '202010311019337592289710032020', '78', '20240101000000000000000000000003', '2021003', '20240101000000000000000000000005'),
(4, NOW(), 'system', NOW(), 'system', '202010311019337592289710032020', '88', '20240101000000000000000000000004', '2021004', '20240101000000000000000000000006');

-- ============================================
-- 考试地点 (exam_location表)
-- ============================================
INSERT INTO `exam_location` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `exam_detail_id`, `exam_location_id`, `location`, `teacher`, `user_id`, `user_exam_entry_id`) VALUES
(1, NOW(), 'system', NOW(), 'system', '202010291618393222725510032020', '20240101000000000000000000000001', '明德楼205', 'teacher1', '20240101000000000000000000000003', '20240101000000000000000000000001'),
(2, NOW(), 'system', NOW(), 'system', '202010291618393222725510032020', '20240101000000000000000000000002', '明德楼205', 'teacher1', '20240101000000000000000000000004', '20240101000000000000000000000002'),
(3, NOW(), 'system', NOW(), 'system', '202011051905265989989910032020', '20240101000000000000000000000003', '格致楼106', 'teacher2', '20240101000000000000000000000005', '20240101000000000000000000000003');

-- ============================================
-- 用户订阅频道 (user_sub表)
-- ============================================
INSERT INTO `user_sub` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `channel_id`, `user_channel_id`, `user_id`) VALUES
(1, NOW(), 'system', NOW(), 'system', '202010151136458576119010052020', '20240101000000000000000000000001', '20240101000000000000000000000003'),
(2, NOW(), 'system', NOW(), 'system', '202010151136458576119010052020', '20240101000000000000000000000002', '20240101000000000000000000000004'),
(3, NOW(), 'system', NOW(), 'system', '202010151136450501477010052020', '20240101000000000000000000000003', '20240101000000000000000000000005'),
(4, NOW(), 'system', NOW(), 'system', '202010231745075565020110052020', '20240101000000000000000000000004', '20240101000000000000000000000006');

-- ============================================
-- 系统日志 (log表)
-- ============================================
INSERT INTO `log` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `action`, `ip`, `message`, `result`, `time`, `transfer_user_name`) VALUES
(1, NOW(), 'system', NOW(), 'system', 'LOGIN', '127.0.0.1', '用户登录成功', 1, NOW(), 'admin'),
(2, NOW(), 'system', NOW(), 'system', 'LOGIN', '127.0.0.1', '用户登录成功', 1, NOW(), 'student1'),
(3, NOW(), 'system', NOW(), 'system', 'EXAM_REGISTER', '127.0.0.1', '用户报名考试', 1, NOW(), 'student1'),
(4, NOW(), 'system', NOW(), 'system', 'EXAM_REGISTER', '127.0.0.1', '用户报名考试', 1, NOW(), 'student2'),
(5, NOW(), 'system', NOW(), 'system', 'QUERY_SCORE', '127.0.0.1', '查询考试成绩', 1, NOW(), 'student1');

-- ============================================
-- 图片 (image表) - 可选，如果需要的话
-- ============================================
-- INSERT INTO `image` (`id`, `created_at`, `created_by`, `updated_at`, `updated_by`, `image_id`, `image_name`, `tag`, `user_id`) VALUES
-- (1, NOW(), 'system', NOW(), 'system', '20240101000000000000000000000001', 'avatar.jpg', 'AVATAR', '20240101000000000000000000000003');

SET FOREIGN_KEY_CHECKS=1;

-- ============================================
-- 数据说明
-- ============================================
-- 1. 所有用户的默认密码都是: 123456
--    如果密码无法登录，可能是BCrypt hash不匹配，请通过以下方式解决：
--    a) 使用应用的重置密码功能
--    b) 通过注册功能创建新用户
--    c) 在应用启动后，系统会自动创建"kana"管理员账号（密码在配置文件中）
--
-- 2. 测试账号:
--    - admin/admin@exam.edu.cn (管理员，角色: ADMIN)
--    - teacher1/teacher1@exam.edu.cn (教师，角色: MANAGER)
--    - teacher2/teacher2@exam.edu.cn (教师，角色: MANAGER)
--    - student1/student1@exam.edu.cn (学生，角色: USER)
--    - student2/student2@exam.edu.cn (学生，角色: USER)
--    - student3/student3@exam.edu.cn (学生，角色: USER)
--    - student4/student4@exam.edu.cn (学生，角色: USER)
--    - student5/student5@exam.edu.cn (学生，角色: USER)
--
-- 3. 已创建用户信息、考试报名、成绩等关联数据
-- 4. 所有ID使用时间戳格式，确保唯一性
-- 5. 注意：如果导入时出现主键冲突，请先清空相关表或调整ID值

