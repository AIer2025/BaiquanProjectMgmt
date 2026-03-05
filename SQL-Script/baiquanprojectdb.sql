/*
 Navicat Premium Data Transfer

 Source Server         : LocalPC-mySQL-Server
 Source Server Type    : MySQL
 Source Server Version : 80405 (8.4.5)
 Source Host           : localhost:3306
 Source Schema         : baiquanprojectdb

 Target Server Type    : MySQL
 Target Server Version : 80405 (8.4.5)
 File Encoding         : 65001

 Date: 05/03/2026 09:58:01
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for deliverable_definitions
-- ----------------------------
DROP TABLE IF EXISTS `deliverable_definitions`;
CREATE TABLE `deliverable_definitions`  (
  `DefID` int NOT NULL AUTO_INCREMENT,
  `ProjectID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PhaseCode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DocTemplateName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '成果物模板名称',
  `AllowedFormats` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'PDF,WORD' COMMENT '允许格式:WORD,Excel,PDF,MD,Zip,TXT',
  `MinCount` int NULL DEFAULT 1 COMMENT '最少数量',
  `MaxCount` int NULL DEFAULT NULL COMMENT '最多数量(NULL=不限)',
  `MaxSizeMB` int NULL DEFAULT 50 COMMENT '单文件最大MB(NULL=不限)',
  `IsRequired` tinyint(1) NULL DEFAULT 1 COMMENT '是否必需',
  `Description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '说明',
  PRIMARY KEY (`DefID`) USING BTREE,
  INDEX `FK_dd_project`(`ProjectID` ASC) USING BTREE,
  CONSTRAINT `FK_deldefs_project` FOREIGN KEY (`ProjectID`) REFERENCES `projects` (`ProjectID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 100 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '成果物定义(自定义模板)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of deliverable_definitions
-- ----------------------------
INSERT INTO `deliverable_definitions` VALUES (1, 'PRJ_DL_0010', 'PRP', 'URD(User Requirement Document)文档', 'PDF,WORD', 1, NULL, 50, 1, '用户需求规格说明书');
INSERT INTO `deliverable_definitions` VALUES (2, 'PRJ_DL_0010', 'PRP', '硬件BOM表', 'Excel', 1, NULL, 20, 1, '硬件物料清单');
INSERT INTO `deliverable_definitions` VALUES (3, 'PRJ_DL_0010', 'HIP', '上电硬件动作确认表', 'Excel,PDF', 1, NULL, 20, 1, '硬件上电后各动作确认');
INSERT INTO `deliverable_definitions` VALUES (4, 'PRJ_DL_0010', 'HIP', '点位校对表', 'Excel', 1, NULL, 20, 1, 'PLC点位与硬件实际对照');
INSERT INTO `deliverable_definitions` VALUES (5, 'PRJ_DL_0010', 'ICP', 'PLC程序测试报告', 'PDF,WORD', 1, NULL, 50, 1, 'PLC程序调试完成测试报告');
INSERT INTO `deliverable_definitions` VALUES (6, 'PRJ_DL_0010', 'SDP', '模块/平台测试报告', 'PDF,WORD', 1, NULL, 50, 1, '单平台模块级验证报告');
INSERT INTO `deliverable_definitions` VALUES (7, 'PRJ_DL_0010', 'ODP', '联机调试实验报告', 'PDF,WORD', 1, NULL, 50, 1, '全流程空跑调试报告');
INSERT INTO `deliverable_definitions` VALUES (8, 'PRJ_DL_0010', 'MVP', '带料验证测试报告', 'PDF,WORD', 1, NULL, 50, 1, '实际样品测试报告');
INSERT INTO `deliverable_definitions` VALUES (9, 'PRJ_DL_0010', 'FVP', '系统设置安装程序包', 'Zip', 1, NULL, 500, 1, 'CI-CD-SetupFactory打包');
INSERT INTO `deliverable_definitions` VALUES (10, 'PRJ_DL_0010', 'FVP', '用户操作手册', 'PDF,WORD', 1, NULL, 50, 1, '系统操作说明文档');
INSERT INTO `deliverable_definitions` VALUES (11, 'PRJ_DL_0010', 'CDP', '现场安装调试手顺', 'PDF,WORD', 1, NULL, 50, 1, '安装步骤说明');
INSERT INTO `deliverable_definitions` VALUES (12, 'PRJ_DL_0010', 'CDP', '用户培训计划', 'PDF,WORD,Excel', 1, NULL, 20, 1, '培训日程安排');
INSERT INTO `deliverable_definitions` VALUES (13, 'PRJ_DL_0010', 'CDP', '用户培训文档', 'PDF,WORD', 1, NULL, 100, 1, '培训教材');
INSERT INTO `deliverable_definitions` VALUES (14, 'PRJ_DL_0010', 'CDP', '用户验收报告', 'PDF,WORD', 1, 1, 20, 1, '最终验收签字报告');
INSERT INTO `deliverable_definitions` VALUES (15, 'PRJ_DL_0001', 'PRP', 'URD(User Requirement Document)文档', 'PDF,WORD', 1, NULL, 50, 1, '用户需求规格说明书');
INSERT INTO `deliverable_definitions` VALUES (16, 'PRJ_DL_0001', 'PRP', '硬件BOM表', 'Excel', 1, NULL, 20, 1, '硬件物料清单');
INSERT INTO `deliverable_definitions` VALUES (17, 'PRJ_DL_0001', 'HIP', '上电硬件动作确认表', 'Excel,PDF', 1, NULL, 20, 1, '硬件上电后各动作确认');
INSERT INTO `deliverable_definitions` VALUES (18, 'PRJ_DL_0001', 'HIP', '点位校对表', 'Excel', 1, NULL, 20, 1, 'PLC点位与硬件实际对照');
INSERT INTO `deliverable_definitions` VALUES (19, 'PRJ_DL_0001', 'ICP', 'PLC程序测试报告', 'PDF,WORD', 1, NULL, 50, 1, 'PLC程序调试完成测试报告');
INSERT INTO `deliverable_definitions` VALUES (20, 'PRJ_DL_0001', 'SDP', '模块/平台测试报告', 'PDF,WORD', 1, NULL, 50, 1, '单平台模块级验证报告');
INSERT INTO `deliverable_definitions` VALUES (21, 'PRJ_DL_0001', 'ODP', '联机调试实验报告', 'PDF,WORD', 1, NULL, 50, 1, '全流程空跑调试报告');
INSERT INTO `deliverable_definitions` VALUES (22, 'PRJ_DL_0001', 'MVP', '带料验证测试报告', 'PDF,WORD', 1, NULL, 50, 1, '实际样品测试报告');
INSERT INTO `deliverable_definitions` VALUES (23, 'PRJ_DL_0001', 'FVP', '系统设置安装程序包', 'Zip', 1, NULL, 500, 1, 'CI-CD-SetupFactory打包');
INSERT INTO `deliverable_definitions` VALUES (24, 'PRJ_DL_0001', 'FVP', '用户操作手册', 'PDF,WORD', 1, NULL, 50, 1, '系统操作说明文档');
INSERT INTO `deliverable_definitions` VALUES (25, 'PRJ_DL_0001', 'CDP', '现场安装调试手顺', 'PDF,WORD', 1, NULL, 50, 1, '安装步骤说明');
INSERT INTO `deliverable_definitions` VALUES (26, 'PRJ_DL_0001', 'CDP', '用户培训计划', 'PDF,WORD,Excel', 1, NULL, 20, 1, '培训日程安排');
INSERT INTO `deliverable_definitions` VALUES (27, 'PRJ_DL_0001', 'CDP', '用户培训文档', 'PDF,WORD', 1, NULL, 100, 1, '培训教材');
INSERT INTO `deliverable_definitions` VALUES (28, 'PRJ_DL_0001', 'CDP', '用户验收报告', 'PDF,WORD', 1, 1, 20, 1, '最终验收签字报告');
INSERT INTO `deliverable_definitions` VALUES (50, 'PRJ_RD_0001', 'AIP', '项目立项申请书', 'PDF,WORD', 1, 1, 20, 1, '项目立项申请及批准文件');
INSERT INTO `deliverable_definitions` VALUES (51, 'PRJ_RD_0001', 'AIP', '项目章程', 'PDF,WORD', 1, 1, 20, 1, '项目范围、目标、资源定义');
INSERT INTO `deliverable_definitions` VALUES (52, 'PRJ_RD_0001', 'PCP', '软件设计文档(SDD)', 'PDF,WORD,MD', 1, NULL, 50, 1, '软件架构与详细设计说明');
INSERT INTO `deliverable_definitions` VALUES (53, 'PRJ_RD_0001', 'PCP', '源代码包', 'Zip', 1, NULL, 500, 1, '完整源代码压缩包');
INSERT INTO `deliverable_definitions` VALUES (54, 'PRJ_RD_0001', 'UTP', '单体测试报告', 'PDF,WORD,Excel', 1, NULL, 50, 1, '各模块单元测试结果报告');
INSERT INTO `deliverable_definitions` VALUES (55, 'PRJ_RD_0001', 'ITP', '集成测试报告', 'PDF,WORD', 1, NULL, 50, 1, '系统集成测试报告');
INSERT INTO `deliverable_definitions` VALUES (56, 'PRJ_RD_0001', 'SHP', '软硬件联调测试报告', 'PDF,WORD', 1, NULL, 50, 1, '软件与硬件结合测试报告');
INSERT INTO `deliverable_definitions` VALUES (57, 'PRJ_RD_0001', 'PDP', '用户操作手册', 'PDF,WORD', 1, NULL, 100, 1, '系统用户操作指南');
INSERT INTO `deliverable_definitions` VALUES (58, 'PRJ_RD_0001', 'PDP', '安装部署包', 'Zip', 1, NULL, 500, 1, '软件安装包及部署说明');

-- ----------------------------
-- Table structure for deliverables
-- ----------------------------
DROP TABLE IF EXISTS `deliverables`;
CREATE TABLE `deliverables`  (
  `DocID` int NOT NULL AUTO_INCREMENT,
  `PhaseID` int NOT NULL,
  `DocName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '文档名称',
  `FilePath` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文件存储路径',
  `FileFormat` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '文件格式',
  `FileSizeMB` decimal(10, 2) NULL DEFAULT NULL COMMENT '文件大小MB',
  `UploadTime` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `UploadedByUserID` int NULL DEFAULT NULL COMMENT '上传人',
  `IsRequired` tinyint(1) NULL DEFAULT 1,
  `UploadStatus` enum('未上传','已上传') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '未上传' COMMENT '上传状态',
  `ReviewStatus` enum('未审核','已审核') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '未审核' COMMENT '审核状态',
  `ReviewPassed` tinyint(1) NULL DEFAULT 0 COMMENT '成果物是否通过评审',
  `ReviewComment` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '成果物评审意见',
  PRIMARY KEY (`DocID`) USING BTREE,
  INDEX `FK_del_phase`(`PhaseID` ASC) USING BTREE,
  CONSTRAINT `FK_deliverables_phase` FOREIGN KEY (`PhaseID`) REFERENCES `projectphases` (`PhaseID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '成果物上传记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of deliverables
-- ----------------------------
INSERT INTO `deliverables` VALUES (1, 73, 'URD(User Requirement Document)文档', '/uploads/PRJ_DL_0010/URD_V1.pdf', 'PDF', 2.50, '2026-03-03 18:30:16', 2, 1, '已上传', '已审核', 1, '评审通过');
INSERT INTO `deliverables` VALUES (2, 73, '硬件BOM表', '/uploads/PRJ_DL_0010/BOM_V1.xlsx', 'Excel', 0.85, '2026-03-03 18:30:16', 4, 1, '已上传', '已审核', 1, '评审通过');
INSERT INTO `deliverables` VALUES (3, 1, 'URD(User Requirement Document)文档', '/uploads/PRJ_DL_0001/URD_V1.pdf', 'PDF', 1.80, '2026-03-03 18:30:16', 2, 1, '已上传', '已审核', 1, '评审通过');
INSERT INTO `deliverables` VALUES (4, 1, '硬件BOM表', '/uploads/PRJ_DL_0001/BOM_V1.xlsx', 'Excel', 0.60, '2026-03-03 18:30:16', 4, 1, '已上传', '已审核', 1, '评审通过');
INSERT INTO `deliverables` VALUES (5, 17, 'URD(User Requirement Document)文档', '/uploads/PRJ_DL_0003/URD_V1.pdf', 'PDF', 3.20, '2026-02-04 10:00:00', 2, 1, '已上传', '已审核', 1, '评审通过');
INSERT INTO `deliverables` VALUES (6, 17, '硬件BOM表', '/uploads/PRJ_DL_0003/BOM_V1.xlsx', 'Excel', 1.10, '2026-02-04 10:00:00', 4, 1, '已上传', '已审核', 1, '评审通过');
INSERT INTO `deliverables` VALUES (7, 18, '上电硬件动作确认表', '/uploads/PRJ_DL_0003/HIP_Power_Confirm.xlsx', 'Excel', 0.45, '2026-02-28 14:00:00', 4, 1, '已上传', '已审核', 1, '评审通过');
INSERT INTO `deliverables` VALUES (8, 18, '点位校对表', '/uploads/PRJ_DL_0003/HIP_Point_Check.xlsx', 'Excel', 0.38, '2026-02-28 14:00:00', 7, 1, '已上传', '已审核', 1, '评审通过');

-- ----------------------------
-- Table structure for open_issues
-- ----------------------------
DROP TABLE IF EXISTS `open_issues`;
CREATE TABLE `open_issues`  (
  `IssueID` int NOT NULL AUTO_INCREMENT,
  `ProjectID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PhaseCode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '所属阶段',
  `IssueTitle` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '问题标题',
  `IssueDescription` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '问题描述',
  `Priority` enum('Low','Medium','High','Critical') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'Medium',
  `Status` enum('Open','InProgress','Resolved','Closed') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'Open',
  `AssignedTo` int NULL DEFAULT NULL COMMENT '负责人',
  `CreatedBy` int NULL DEFAULT NULL COMMENT '创建人',
  `CreatedAt` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `ResolvedAt` datetime NULL DEFAULT NULL,
  `ClosedAt` datetime NULL DEFAULT NULL,
  `Resolution` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '解决方案',
  PRIMARY KEY (`IssueID`) USING BTREE,
  INDEX `FK_issue_project`(`ProjectID` ASC) USING BTREE,
  CONSTRAINT `FK_issues_project` FOREIGN KEY (`ProjectID`) REFERENCES `projects` (`ProjectID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = 'Open Issue管理' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of open_issues
-- ----------------------------
INSERT INTO `open_issues` VALUES (1, 'PRJ_DL_0010', 'HIP', '传感器信号不稳定', '温度传感器在连续工作2小时后信号出现漂移', 'High', 'Open', 4, 2, '2026-03-03 15:00:00', NULL, NULL, NULL);
INSERT INTO `open_issues` VALUES (2, 'PRJ_DL_0010', 'PRP', 'BOM中缺少备用电机型号', '需补充备用电机的具体型号和供应商信息', 'Medium', 'Resolved', 4, 2, '2026-03-01 10:00:00', '2026-03-04 10:00:00', NULL, '已补充至BOM V1.1');
INSERT INTO `open_issues` VALUES (3, 'PRJ_DL_0001', 'HIP', '机械臂运动范围受限', '安装空间不足导致机械臂运动范围需重新规划', 'High', 'InProgress', 4, 2, '2026-03-04 09:00:00', NULL, NULL, NULL);
INSERT INTO `open_issues` VALUES (4, 'PRJ_DL_0010', 'HIP', '急停按钮响应延迟', '急停按钮按下后PLC响应时间超过500ms', 'Critical', 'Open', 7, 2, '2026-03-03 16:30:00', NULL, NULL, NULL);
INSERT INTO `open_issues` VALUES (5, 'PRJ_DL_0003', 'ICP', 'PLC通信协议不匹配', '上位机与PLC之间Modbus通信协议版本不一致', 'High', 'InProgress', 7, 2, '2026-03-02 10:00:00', NULL, NULL, NULL);
INSERT INTO `open_issues` VALUES (6, 'PRJ_RD_0001', 'PCP', '数据库连接池泄漏', '长时间运行后数据库连接池耗尽', 'Critical', 'InProgress', 5, 3, '2026-02-20 14:00:00', NULL, NULL, NULL);
INSERT INTO `open_issues` VALUES (7, 'PRJ_RD_0002', 'UTP', '单元测试覆盖率不足', '部分核心模块测试覆盖率低于80%', 'Medium', 'Open', 5, 3, '2026-02-25 09:00:00', NULL, NULL, NULL);

-- ----------------------------
-- Table structure for project_logs
-- ----------------------------
DROP TABLE IF EXISTS `project_logs`;
CREATE TABLE `project_logs`  (
  `LogID` int NOT NULL AUTO_INCREMENT,
  `ProjectID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Action` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '操作类型',
  `Detail` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '操作详情',
  `OperatorID` int NULL DEFAULT NULL COMMENT '操作人',
  `CreatedAt` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`LogID`) USING BTREE,
  INDEX `IDX_log_project`(`ProjectID` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 15 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '项目操作日志' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of project_logs
-- ----------------------------
INSERT INTO `project_logs` VALUES (1, 'PRJ_DL_0010', 'PHASE_REVIEW_PASSED', 'PRP阶段评审通过', 1, '2026-03-05 10:00:00');
INSERT INTO `project_logs` VALUES (2, 'PRJ_DL_0010', 'ADMIN_CONFIRMED', 'PRP阶段管理员确认,项目推进至HIP', 1, '2026-03-05 10:05:00');
INSERT INTO `project_logs` VALUES (3, 'PRJ_DL_0001', 'PHASE_REVIEW_PASSED', 'PRP阶段评审通过', 1, '2026-03-03 16:00:00');
INSERT INTO `project_logs` VALUES (4, 'PRJ_DL_0001', 'ADMIN_CONFIRMED', 'PRP阶段管理员确认,项目推进至HIP', 1, '2026-03-03 16:05:00');
INSERT INTO `project_logs` VALUES (5, 'PRJ_DL_0010', 'ISSUE_CREATED', '创建Issue: 传感器信号不稳定 [High]', 2, '2026-03-03 15:00:00');
INSERT INTO `project_logs` VALUES (6, 'PRJ_DL_0010', 'ISSUE_CREATED', '创建Issue: 急停按钮响应延迟 [Critical]', 2, '2026-03-03 16:30:00');
INSERT INTO `project_logs` VALUES (7, 'PRJ_DL_0003', 'PHASE_REVIEW_PASSED', 'PRP阶段评审通过', 1, '2026-02-05 10:00:00');
INSERT INTO `project_logs` VALUES (8, 'PRJ_DL_0003', 'ADMIN_CONFIRMED', 'PRP阶段管理员确认,项目推进至HIP', 1, '2026-02-05 10:05:00');
INSERT INTO `project_logs` VALUES (9, 'PRJ_DL_0003', 'PHASE_REVIEW_PASSED', 'HIP阶段评审通过', 1, '2026-02-28 15:00:00');
INSERT INTO `project_logs` VALUES (10, 'PRJ_DL_0003', 'ADMIN_CONFIRMED', 'HIP阶段管理员确认,项目推进至ICP', 1, '2026-02-28 15:05:00');

-- ----------------------------
-- Table structure for projectphases
-- ----------------------------
DROP TABLE IF EXISTS `projectphases`;
CREATE TABLE `projectphases`  (
  `PhaseID` int NOT NULL AUTO_INCREMENT,
  `ProjectID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PhaseCode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '阶段代码',
  `PhaseName` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '阶段中文名',
  `PlannedStartDate` date NULL DEFAULT NULL COMMENT '计划开始日期',
  `PlannedEndDate` date NULL DEFAULT NULL COMMENT '计划结束日期',
  `ActualStartDate` date NULL DEFAULT NULL COMMENT '实际开始日期',
  `ActualEndDate` date NULL DEFAULT NULL COMMENT '实际结束日期',
  `ReviewStatus` enum('Pending','Passed','Failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'Pending' COMMENT '评审状态',
  `ReviewComments` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '评审意见',
  `AdminConfirmed` tinyint(1) NULL DEFAULT 0 COMMENT '管理员是否确认',
  `AdminConfirmTime` datetime NULL DEFAULT NULL COMMENT '管理员确认时间',
  PRIMARY KEY (`PhaseID`) USING BTREE,
  INDEX `FK_phase_project`(`ProjectID` ASC) USING BTREE,
  CONSTRAINT `FK_phases_project` FOREIGN KEY (`ProjectID`) REFERENCES `projects` (`ProjectID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 200 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '项目阶段表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of projectphases
-- ----------------------------
INSERT INTO `projectphases` VALUES (1, 'PRJ_DL_0001', 'PRP', '方案设计(PRP)', '2026-02-15', '2026-03-11', '2026-02-15', '2026-03-03', 'Passed', '需求评审通过', 1, '2026-03-03 16:00:00');
INSERT INTO `projectphases` VALUES (2, 'PRJ_DL_0001', 'HIP', '硬件集成(HIP)', '2026-03-04', '2026-03-21', '2026-03-04', NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (3, 'PRJ_DL_0001', 'ICP', '工控封装(ICP)', '2026-03-22', '2026-03-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (4, 'PRJ_DL_0001', 'SDP', '单平台调试(SDP)', '2026-04-01', '2026-04-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (5, 'PRJ_DL_0001', 'ODP', '联机调试(ODP)', '2026-04-11', '2026-04-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (6, 'PRJ_DL_0001', 'MVP', '带料验证(MVP)', '2026-04-21', '2026-04-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (7, 'PRJ_DL_0001', 'FVP', '出厂验证(FVP)', '2026-05-01', '2026-05-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (8, 'PRJ_DL_0001', 'CDP', '现场交付(CDP)', '2026-05-11', '2026-05-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (9, 'PRJ_DL_0002', 'PRP', '方案设计(PRP)', '2026-03-01', '2026-03-20', '2026-03-01', NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (10, 'PRJ_DL_0002', 'HIP', '硬件集成(HIP)', '2026-03-21', '2026-04-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (11, 'PRJ_DL_0002', 'ICP', '工控封装(ICP)', '2026-04-11', '2026-04-25', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (12, 'PRJ_DL_0002', 'SDP', '单平台调试(SDP)', '2026-04-26', '2026-05-05', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (13, 'PRJ_DL_0002', 'ODP', '联机调试(ODP)', '2026-05-06', '2026-05-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (14, 'PRJ_DL_0002', 'MVP', '带料验证(MVP)', '2026-05-16', '2026-05-25', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (15, 'PRJ_DL_0002', 'FVP', '出厂验证(FVP)', '2026-05-26', '2026-06-05', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (16, 'PRJ_DL_0002', 'CDP', '现场交付(CDP)', '2026-06-06', '2026-06-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (17, 'PRJ_DL_0003', 'PRP', '方案设计(PRP)', '2026-01-15', '2026-02-05', '2026-01-15', '2026-02-04', 'Passed', 'URD与BOM评审通过', 1, '2026-02-05 10:00:00');
INSERT INTO `projectphases` VALUES (18, 'PRJ_DL_0003', 'HIP', '硬件集成(HIP)', '2026-02-06', '2026-02-28', '2026-02-06', '2026-02-28', 'Passed', '上电确认与点位校对完成', 1, '2026-02-28 15:00:00');
INSERT INTO `projectphases` VALUES (19, 'PRJ_DL_0003', 'ICP', '工控封装(ICP)', '2026-03-01', '2026-03-20', '2026-03-01', NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (20, 'PRJ_DL_0003', 'SDP', '单平台调试(SDP)', '2026-03-21', '2026-03-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (21, 'PRJ_DL_0003', 'ODP', '联机调试(ODP)', '2026-04-01', '2026-04-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (22, 'PRJ_DL_0003', 'MVP', '带料验证(MVP)', '2026-04-11', '2026-04-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (23, 'PRJ_DL_0003', 'FVP', '出厂验证(FVP)', '2026-04-21', '2026-04-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (24, 'PRJ_DL_0003', 'CDP', '现场交付(CDP)', '2026-05-01', '2026-05-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (25, 'PRJ_DL_0004', 'PRP', '方案设计(PRP)', '2026-04-01', '2026-04-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (26, 'PRJ_DL_0004', 'HIP', '硬件集成(HIP)', '2026-04-16', '2026-04-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (27, 'PRJ_DL_0004', 'ICP', '工控封装(ICP)', '2026-05-01', '2026-05-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (28, 'PRJ_DL_0004', 'SDP', '单平台调试(SDP)', '2026-05-16', '2026-05-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (29, 'PRJ_DL_0004', 'ODP', '联机调试(ODP)', '2026-06-01', '2026-06-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (30, 'PRJ_DL_0004', 'MVP', '带料验证(MVP)', '2026-06-16', '2026-06-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (31, 'PRJ_DL_0004', 'FVP', '出厂验证(FVP)', '2026-07-01', '2026-07-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (32, 'PRJ_DL_0004', 'CDP', '现场交付(CDP)', '2026-07-11', '2026-07-25', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (33, 'PRJ_DL_0005', 'PRP', '方案设计(PRP)', '2026-05-01', '2026-05-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (34, 'PRJ_DL_0005', 'HIP', '硬件集成(HIP)', '2026-05-16', '2026-05-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (35, 'PRJ_DL_0005', 'ICP', '工控封装(ICP)', '2026-06-01', '2026-06-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (36, 'PRJ_DL_0005', 'SDP', '单平台调试(SDP)', '2026-06-16', '2026-06-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (37, 'PRJ_DL_0005', 'ODP', '联机调试(ODP)', '2026-07-01', '2026-07-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (38, 'PRJ_DL_0005', 'MVP', '带料验证(MVP)', '2026-07-16', '2026-07-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (39, 'PRJ_DL_0005', 'FVP', '出厂验证(FVP)', '2026-08-01', '2026-08-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (40, 'PRJ_DL_0005', 'CDP', '现场交付(CDP)', '2026-08-11', '2026-08-25', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (41, 'PRJ_DL_0006', 'PRP', '方案设计(PRP)', '2026-04-15', '2026-04-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (42, 'PRJ_DL_0006', 'HIP', '硬件集成(HIP)', '2026-05-01', '2026-05-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (43, 'PRJ_DL_0006', 'ICP', '工控封装(ICP)', '2026-05-21', '2026-06-05', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (44, 'PRJ_DL_0006', 'SDP', '单平台调试(SDP)', '2026-06-06', '2026-06-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (45, 'PRJ_DL_0006', 'ODP', '联机调试(ODP)', '2026-06-21', '2026-07-05', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (46, 'PRJ_DL_0006', 'MVP', '带料验证(MVP)', '2026-07-06', '2026-07-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (47, 'PRJ_DL_0006', 'FVP', '出厂验证(FVP)', '2026-07-21', '2026-07-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (48, 'PRJ_DL_0006', 'CDP', '现场交付(CDP)', '2026-08-01', '2026-08-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (49, 'PRJ_DL_0007', 'PRP', '方案设计(PRP)', '2026-06-01', '2026-06-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (50, 'PRJ_DL_0007', 'HIP', '硬件集成(HIP)', '2026-06-16', '2026-06-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (51, 'PRJ_DL_0007', 'ICP', '工控封装(ICP)', '2026-07-01', '2026-07-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (52, 'PRJ_DL_0007', 'SDP', '单平台调试(SDP)', '2026-07-16', '2026-07-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (53, 'PRJ_DL_0007', 'ODP', '联机调试(ODP)', '2026-08-01', '2026-08-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (54, 'PRJ_DL_0007', 'MVP', '带料验证(MVP)', '2026-08-16', '2026-08-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (55, 'PRJ_DL_0007', 'FVP', '出厂验证(FVP)', '2026-09-01', '2026-09-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (56, 'PRJ_DL_0007', 'CDP', '现场交付(CDP)', '2026-09-11', '2026-09-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (57, 'PRJ_DL_0008', 'PRP', '方案设计(PRP)', '2026-05-15', '2026-05-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (58, 'PRJ_DL_0008', 'HIP', '硬件集成(HIP)', '2026-06-01', '2026-06-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (59, 'PRJ_DL_0008', 'ICP', '工控封装(ICP)', '2026-06-21', '2026-07-05', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (60, 'PRJ_DL_0008', 'SDP', '单平台调试(SDP)', '2026-07-06', '2026-07-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (61, 'PRJ_DL_0008', 'ODP', '联机调试(ODP)', '2026-07-21', '2026-07-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (62, 'PRJ_DL_0008', 'MVP', '带料验证(MVP)', '2026-08-01', '2026-08-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (63, 'PRJ_DL_0008', 'FVP', '出厂验证(FVP)', '2026-08-16', '2026-08-25', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (64, 'PRJ_DL_0008', 'CDP', '现场交付(CDP)', '2026-08-26', '2026-09-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (65, 'PRJ_DL_0009', 'PRP', '方案设计(PRP)', '2026-07-01', '2026-07-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (66, 'PRJ_DL_0009', 'HIP', '硬件集成(HIP)', '2026-07-16', '2026-07-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (67, 'PRJ_DL_0009', 'ICP', '工控封装(ICP)', '2026-08-01', '2026-08-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (68, 'PRJ_DL_0009', 'SDP', '单平台调试(SDP)', '2026-08-16', '2026-08-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (69, 'PRJ_DL_0009', 'ODP', '联机调试(ODP)', '2026-09-01', '2026-09-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (70, 'PRJ_DL_0009', 'MVP', '带料验证(MVP)', '2026-09-16', '2026-09-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (71, 'PRJ_DL_0009', 'FVP', '出厂验证(FVP)', '2026-10-01', '2026-10-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (72, 'PRJ_DL_0009', 'CDP', '现场交付(CDP)', '2026-10-11', '2026-10-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (73, 'PRJ_DL_0010', 'PRP', '方案设计(PRP)', '2026-02-10', '2026-03-11', '2026-02-10', '2026-03-05', 'Passed', '需求评审通过,BOM已确认', 1, '2026-03-05 10:00:00');
INSERT INTO `projectphases` VALUES (74, 'PRJ_DL_0010', 'HIP', '硬件集成(HIP)', '2026-03-06', '2026-03-21', '2026-03-06', NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (75, 'PRJ_DL_0010', 'ICP', '工控封装(ICP)', '2026-03-22', '2026-03-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (76, 'PRJ_DL_0010', 'SDP', '单平台调试(SDP)', '2026-04-01', '2026-04-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (77, 'PRJ_DL_0010', 'ODP', '联机调试(ODP)', '2026-04-11', '2026-04-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (78, 'PRJ_DL_0010', 'MVP', '带料验证(MVP)', '2026-04-21', '2026-04-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (79, 'PRJ_DL_0010', 'FVP', '出厂验证(FVP)', '2026-05-01', '2026-05-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (80, 'PRJ_DL_0010', 'CDP', '现场交付(CDP)', '2026-05-11', '2026-05-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (81, 'PRJ_DL_0011', 'PRP', '方案设计(PRP)', '2026-08-01', '2026-08-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (82, 'PRJ_DL_0011', 'HIP', '硬件集成(HIP)', '2026-08-16', '2026-08-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (83, 'PRJ_DL_0011', 'ICP', '工控封装(ICP)', '2026-09-01', '2026-09-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (84, 'PRJ_DL_0011', 'SDP', '单平台调试(SDP)', '2026-09-16', '2026-09-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (85, 'PRJ_DL_0011', 'ODP', '联机调试(ODP)', '2026-10-01', '2026-10-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (86, 'PRJ_DL_0011', 'MVP', '带料验证(MVP)', '2026-10-16', '2026-10-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (87, 'PRJ_DL_0011', 'FVP', '出厂验证(FVP)', '2026-11-01', '2026-11-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (88, 'PRJ_DL_0011', 'CDP', '现场交付(CDP)', '2026-11-11', '2026-11-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (89, 'PRJ_DL_0012', 'PRP', '方案设计(PRP)', '2026-09-01', '2026-09-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (90, 'PRJ_DL_0012', 'HIP', '硬件集成(HIP)', '2026-09-16', '2026-09-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (91, 'PRJ_DL_0012', 'ICP', '工控封装(ICP)', '2026-10-01', '2026-10-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (92, 'PRJ_DL_0012', 'SDP', '单平台调试(SDP)', '2026-10-16', '2026-10-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (93, 'PRJ_DL_0012', 'ODP', '联机调试(ODP)', '2026-11-01', '2026-11-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (94, 'PRJ_DL_0012', 'MVP', '带料验证(MVP)', '2026-11-16', '2026-11-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (95, 'PRJ_DL_0012', 'FVP', '出厂验证(FVP)', '2026-12-01', '2026-12-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (96, 'PRJ_DL_0012', 'CDP', '现场交付(CDP)', '2026-12-11', '2026-12-31', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (97, 'PRJ_DL_0013', 'PRP', '方案设计(PRP)', '2025-06-01', '2025-06-15', '2025-06-01', '2025-06-14', 'Passed', '评审通过', 1, '2025-06-14 15:00:00');
INSERT INTO `projectphases` VALUES (98, 'PRJ_DL_0013', 'HIP', '硬件集成(HIP)', '2025-06-16', '2025-06-30', '2025-06-16', '2025-06-29', 'Passed', '评审通过', 1, '2025-06-29 15:00:00');
INSERT INTO `projectphases` VALUES (99, 'PRJ_DL_0013', 'ICP', '工控封装(ICP)', '2025-07-01', '2025-07-15', '2025-07-01', '2025-07-14', 'Passed', '评审通过', 1, '2025-07-14 15:00:00');
INSERT INTO `projectphases` VALUES (100, 'PRJ_DL_0013', 'SDP', '单平台调试(SDP)', '2025-07-16', '2025-07-31', '2025-07-16', '2025-07-30', 'Passed', '评审通过', 1, '2025-07-30 15:00:00');
INSERT INTO `projectphases` VALUES (101, 'PRJ_DL_0013', 'ODP', '联机调试(ODP)', '2025-08-01', '2025-08-15', '2025-08-01', '2025-08-14', 'Passed', '评审通过', 1, '2025-08-14 15:00:00');
INSERT INTO `projectphases` VALUES (102, 'PRJ_DL_0013', 'MVP', '带料验证(MVP)', '2025-08-16', '2025-08-31', '2025-08-16', '2025-08-30', 'Passed', '评审通过', 1, '2025-08-30 15:00:00');
INSERT INTO `projectphases` VALUES (103, 'PRJ_DL_0013', 'FVP', '出厂验证(FVP)', '2025-09-01', '2025-09-10', '2025-09-01', '2025-09-09', 'Passed', '评审通过', 1, '2025-09-09 15:00:00');
INSERT INTO `projectphases` VALUES (104, 'PRJ_DL_0013', 'CDP', '现场交付(CDP)', '2025-09-11', '2025-09-30', '2025-09-11', '2025-09-28', 'Passed', '现场验收通过', 1, '2025-09-28 15:00:00');
INSERT INTO `projectphases` VALUES (105, 'PRJ_DL_0014', 'PRP', '方案设计(PRP)', '2025-08-01', '2025-08-15', '2025-08-01', '2025-08-14', 'Passed', '评审通过', 1, '2025-08-14 15:00:00');
INSERT INTO `projectphases` VALUES (106, 'PRJ_DL_0014', 'HIP', '硬件集成(HIP)', '2025-08-16', '2025-08-31', '2025-08-16', '2025-08-30', 'Passed', '评审通过', 1, '2025-08-30 15:00:00');
INSERT INTO `projectphases` VALUES (107, 'PRJ_DL_0014', 'ICP', '工控封装(ICP)', '2025-09-01', '2025-09-15', '2025-09-01', '2025-09-14', 'Passed', '评审通过', 1, '2025-09-14 15:00:00');
INSERT INTO `projectphases` VALUES (108, 'PRJ_DL_0014', 'SDP', '单平台调试(SDP)', '2025-09-16', '2025-09-30', '2025-09-16', '2025-09-29', 'Passed', '评审通过', 1, '2025-09-29 15:00:00');
INSERT INTO `projectphases` VALUES (109, 'PRJ_DL_0014', 'ODP', '联机调试(ODP)', '2025-10-01', '2025-10-15', '2025-10-01', '2025-10-14', 'Passed', '评审通过', 1, '2025-10-14 15:00:00');
INSERT INTO `projectphases` VALUES (110, 'PRJ_DL_0014', 'MVP', '带料验证(MVP)', '2025-10-16', '2025-10-31', '2025-10-16', '2025-10-30', 'Passed', '评审通过', 1, '2025-10-30 15:00:00');
INSERT INTO `projectphases` VALUES (111, 'PRJ_DL_0014', 'FVP', '出厂验证(FVP)', '2025-11-01', '2025-11-10', '2025-11-01', '2025-11-09', 'Passed', '评审通过', 1, '2025-11-09 15:00:00');
INSERT INTO `projectphases` VALUES (112, 'PRJ_DL_0014', 'CDP', '现场交付(CDP)', '2025-11-11', '2025-11-30', '2025-11-11', '2025-11-28', 'Passed', '现场验收通过', 1, '2025-11-28 15:00:00');
INSERT INTO `projectphases` VALUES (113, 'PRJ_DL_0015', 'PRP', '方案设计(PRP)', '2025-03-01', '2025-03-15', '2025-03-01', '2025-03-14', 'Passed', '评审通过', 1, '2025-03-14 15:00:00');
INSERT INTO `projectphases` VALUES (114, 'PRJ_DL_0015', 'HIP', '硬件集成(HIP)', '2025-03-16', '2025-03-31', '2025-03-16', '2025-03-30', 'Passed', '评审通过', 1, '2025-03-30 15:00:00');
INSERT INTO `projectphases` VALUES (115, 'PRJ_DL_0015', 'ICP', '工控封装(ICP)', '2025-04-01', '2025-04-15', '2025-04-01', '2025-04-14', 'Passed', '评审通过', 1, '2025-04-14 15:00:00');
INSERT INTO `projectphases` VALUES (116, 'PRJ_DL_0015', 'SDP', '单平台调试(SDP)', '2025-04-16', '2025-04-30', '2025-04-16', '2025-04-29', 'Passed', '评审通过', 1, '2025-04-29 15:00:00');
INSERT INTO `projectphases` VALUES (117, 'PRJ_DL_0015', 'ODP', '联机调试(ODP)', '2025-05-01', '2025-05-15', '2025-05-01', '2025-05-14', 'Passed', '评审通过', 1, '2025-05-14 15:00:00');
INSERT INTO `projectphases` VALUES (118, 'PRJ_DL_0015', 'MVP', '带料验证(MVP)', '2025-05-16', '2025-05-31', '2025-05-16', '2025-05-30', 'Passed', '评审通过', 1, '2025-05-30 15:00:00');
INSERT INTO `projectphases` VALUES (119, 'PRJ_DL_0015', 'FVP', '出厂验证(FVP)', '2025-06-01', '2025-06-10', '2025-06-01', '2025-06-09', 'Passed', '评审通过', 1, '2025-06-09 15:00:00');
INSERT INTO `projectphases` VALUES (120, 'PRJ_DL_0015', 'CDP', '现场交付(CDP)', '2025-06-11', '2025-06-30', '2025-06-11', '2025-06-28', 'Passed', '现场验收通过', 1, '2025-06-28 15:00:00');
INSERT INTO `projectphases` VALUES (130, 'PRJ_RD_0001', 'AIP', '项目立项(AIP)', '2026-01-01', '2026-01-15', '2026-01-01', '2026-01-14', 'Passed', '立项审批通过', 1, '2026-01-14 15:00:00');
INSERT INTO `projectphases` VALUES (131, 'PRJ_RD_0001', 'PCP', '项目编码(PCP)', '2026-01-16', '2026-03-31', '2026-01-16', NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (132, 'PRJ_RD_0001', 'UTP', '单体测试(UTP)', '2026-04-01', '2026-04-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (133, 'PRJ_RD_0001', 'ITP', '集成测试(ITP)', '2026-05-01', '2026-05-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (134, 'PRJ_RD_0001', 'SHP', '软硬件结合测试(SHP)', '2026-05-21', '2026-06-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (135, 'PRJ_RD_0001', 'PDP', '项目交付(PDP)', '2026-06-11', '2026-06-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (136, 'PRJ_RD_0002', 'AIP', '项目立项(AIP)', '2025-10-01', '2025-10-15', '2025-10-01', '2025-10-14', 'Passed', '立项审批通过', 1, '2025-10-14 15:00:00');
INSERT INTO `projectphases` VALUES (137, 'PRJ_RD_0002', 'PCP', '项目编码(PCP)', '2025-10-16', '2026-01-31', '2025-10-16', '2026-01-30', 'Passed', '编码阶段完成', 1, '2026-01-30 15:00:00');
INSERT INTO `projectphases` VALUES (138, 'PRJ_RD_0002', 'UTP', '单体测试(UTP)', '2026-02-01', '2026-03-31', '2026-02-01', NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (139, 'PRJ_RD_0002', 'ITP', '集成测试(ITP)', '2026-04-01', '2026-04-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (140, 'PRJ_RD_0002', 'SHP', '软硬件结合测试(SHP)', '2026-05-01', '2026-05-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (141, 'PRJ_RD_0002', 'PDP', '项目交付(PDP)', '2026-05-21', '2026-06-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (142, 'PRJ_RD_0003', 'AIP', '项目立项(AIP)', '2025-09-01', '2025-09-15', '2025-09-01', '2025-09-14', 'Passed', '立项审批通过', 1, '2025-09-14 15:00:00');
INSERT INTO `projectphases` VALUES (143, 'PRJ_RD_0003', 'PCP', '项目编码(PCP)', '2025-09-16', '2025-12-31', '2025-09-16', '2025-12-30', 'Passed', '编码阶段完成', 1, '2025-12-30 15:00:00');
INSERT INTO `projectphases` VALUES (144, 'PRJ_RD_0003', 'UTP', '单体测试(UTP)', '2026-01-01', '2026-02-15', '2026-01-01', '2026-02-14', 'Passed', '单体测试通过', 1, '2026-02-14 15:00:00');
INSERT INTO `projectphases` VALUES (145, 'PRJ_RD_0003', 'ITP', '集成测试(ITP)', '2026-02-15', '2026-03-31', '2026-02-15', NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (146, 'PRJ_RD_0003', 'SHP', '软硬件结合测试(SHP)', '2026-04-01', '2026-04-20', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (147, 'PRJ_RD_0003', 'PDP', '项目交付(PDP)', '2026-04-21', '2026-05-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (148, 'PRJ_RD_0004', 'AIP', '项目立项(AIP)', '2026-02-15', '2026-03-15', '2026-02-15', NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (149, 'PRJ_RD_0004', 'PCP', '项目编码(PCP)', '2026-03-16', '2026-06-30', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (150, 'PRJ_RD_0004', 'UTP', '单体测试(UTP)', '2026-07-01', '2026-08-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (151, 'PRJ_RD_0004', 'ITP', '集成测试(ITP)', '2026-08-16', '2026-09-15', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (152, 'PRJ_RD_0004', 'SHP', '软硬件结合测试(SHP)', '2026-09-16', '2026-10-10', NULL, NULL, 'Pending', NULL, 0, NULL);
INSERT INTO `projectphases` VALUES (153, 'PRJ_RD_0004', 'PDP', '项目交付(PDP)', '2026-10-11', '2026-10-31', NULL, NULL, 'Pending', NULL, 0, NULL);

-- ----------------------------
-- Table structure for projects
-- ----------------------------
DROP TABLE IF EXISTS `projects`;
CREATE TABLE `projects`  (
  `ProjectID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '项目编号(PRJ_RD_XXXX/PRJ_DL_XXXX)',
  `ProjectName` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '项目名称',
  `ProjectType` enum('RD','DL') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT 'RD=研发项目, DL=交付项目',
  `ProjectManagerID` int NULL DEFAULT NULL COMMENT '项目经理',
  `HardwareLeaderID` int NULL DEFAULT NULL COMMENT '硬件负责人',
  `SoftwareLeaderID` int NULL DEFAULT NULL COMMENT '软件负责人',
  `DeliveryEngineerID` int NULL DEFAULT NULL COMMENT '交付工程师',
  `CurrentPhaseCode` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'PRP' COMMENT '当前阶段代码',
  `OverallStatus` enum('Active','Warning_Level1','Warning_Level2','Warning_Level3','Completed') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'Active',
  `PlannedStartDate` date NULL DEFAULT NULL COMMENT '项目计划开始日期',
  `CreatedAt` datetime NULL DEFAULT CURRENT_TIMESTAMP,
  `Description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '项目描述',
  PRIMARY KEY (`ProjectID`) USING BTREE,
  INDEX `FK_PM`(`ProjectManagerID` ASC) USING BTREE,
  CONSTRAINT `FK_projects_pm` FOREIGN KEY (`ProjectManagerID`) REFERENCES `users` (`UserID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '项目主表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of projects
-- ----------------------------
INSERT INTO `projects` VALUES ('PRJ_DL_0001', '血样3.0', 'DL', 2, 4, 5, 6, 'HIP', 'Active', '2026-02-15', '2026-03-03 14:53:32', '血液样品自动化处理系统3.0版本');
INSERT INTO `projects` VALUES ('PRJ_DL_0002', '深圳工厂食品安全QuEChERS-DEMO系统', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-03-01', '2026-03-03 14:53:32', '深圳工厂食品安全快速检测演示系统');
INSERT INTO `projects` VALUES ('PRJ_DL_0003', '北京海关食品安全Demo系统', 'DL', 2, 4, 5, 6, 'ICP', 'Active', '2026-01-15', '2026-03-03 14:53:32', '北京海关食品安全检测Demo');
INSERT INTO `projects` VALUES ('PRJ_DL_0004', '天津中医药大学团泊三号', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-04-01', '2026-03-03 14:53:32', '天津中医药大学自动化实验室');
INSERT INTO `projects` VALUES ('PRJ_DL_0005', '容量瓶体系项目', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-05-01', '2026-03-03 14:53:32', '容量瓶自动化配液体系');
INSERT INTO `projects` VALUES ('PRJ_DL_0006', '天津海河实验室海河一号二代', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-04-15', '2026-03-03 14:53:32', '海河实验室二代系统');
INSERT INTO `projects` VALUES ('PRJ_DL_0007', '长春水质检测实验室', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-06-01', '2026-03-03 14:53:32', '长春水质检测自动化实验室');
INSERT INTO `projects` VALUES ('PRJ_DL_0008', '吉林药检院', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-05-15', '2026-03-03 14:53:32', '吉林省药品检验院自动化系统');
INSERT INTO `projects` VALUES ('PRJ_DL_0009', '食检院Demo项目', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-07-01', '2026-03-03 14:53:32', '食品检验院演示项目');
INSERT INTO `projects` VALUES ('PRJ_DL_0010', '江苏中烟前处理系统', 'DL', 2, 4, 5, 6, 'HIP', 'Warning_Level2', '2026-02-10', '2026-03-03 14:53:32', '江苏中烟烟草前处理自动化系统');
INSERT INTO `projects` VALUES ('PRJ_DL_0011', '中石化研究院项目', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-08-01', '2026-03-03 14:53:32', '中石化研究院自动化检测系统');
INSERT INTO `projects` VALUES ('PRJ_DL_0012', '富集浓缩平台项目', 'DL', 2, 4, 5, 6, 'PRP', 'Active', '2026-09-01', '2026-03-03 14:53:32', '样品富集浓缩自动化平台');
INSERT INTO `projects` VALUES ('PRJ_DL_0013', '小球项目', 'DL', 2, 4, 5, 6, 'CDP', 'Completed', '2025-06-01', '2025-06-01 09:00:00', '小球分拣自动化项目(已完成)');
INSERT INTO `projects` VALUES ('PRJ_DL_0014', '镭铅项目', 'DL', 2, 4, 5, 6, 'CDP', 'Completed', '2025-08-01', '2025-08-01 09:00:00', '镭铅检测自动化项目(已完成)');
INSERT INTO `projects` VALUES ('PRJ_DL_0015', '武汉协和医院血液筛查系统', 'DL', 2, 4, 5, 6, 'CDP', 'Completed', '2025-03-01', '2025-03-01 09:00:00', '武汉协和医院血液自动化筛查系统(已完成)');
INSERT INTO `projects` VALUES ('PRJ_RD_0001', '智慧实验室管理软件-SmartLabOS_V3.0', 'RD', 1, 4, 5, NULL, 'PCP', 'Active', '2026-01-01', '2026-03-03 14:53:32', '智慧实验室管理系统第三代');
INSERT INTO `projects` VALUES ('PRJ_RD_0002', '智慧工厂管理软件-SmartFATOS_V2.0', 'RD', 1, 4, 5, NULL, 'UTP', 'Active', '2025-10-01', '2026-03-03 14:53:32', '智慧工厂管理系统第二代');
INSERT INTO `projects` VALUES ('PRJ_RD_0003', '设备操作软件-EOSV4.0(Equipment Operation Software)', 'RD', 1, 4, 5, NULL, 'ITP', 'Active', '2025-09-01', '2026-03-03 14:53:32', '设备操作软件第四代');
INSERT INTO `projects` VALUES ('PRJ_RD_0004', '在线监测系统-InteliMonitorOS_V2.0', 'RD', 1, 4, 5, NULL, 'AIP', 'Active', '2026-02-15', '2026-03-03 14:53:32', '在线监测系统第二代');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `UserID` int NOT NULL AUTO_INCREMENT,
  `Username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `PasswordHash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `DisplayName` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '显示名称',
  `Role` enum('Administrator','Project Manager','Project Member') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `Email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  PRIMARY KEY (`UserID`) USING BTREE,
  UNIQUE INDEX `UK_Username`(`Username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '系统用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, '贺全虎', 'admin123', '贺全虎', 'Administrator', 'brstone2023@outlook.com');
INSERT INTO `users` VALUES (2, '林雪平', 'pm123', '林雪平', 'Project Manager', 'brstone2023@outlook.com');
INSERT INTO `users` VALUES (3, '王宏伟', 'dev123', '王宏伟', 'Project Member', 'brstone2023@outlook.com');
INSERT INTO `users` VALUES (4, '谭木林', 'hw123', '谭木林', 'Project Member', 'brstone2023@outlook.com');
INSERT INTO `users` VALUES (5, '张炳杰', 'sw123', '张炳杰', 'Project Member', 'brstone2023@outlook.com');
INSERT INTO `users` VALUES (6, '夏德立', 'de123', '夏德立', 'Project Member', 'brstone2023@outlook.com');
INSERT INTO `users` VALUES (7, '李国强', 'dev123', '李国强', 'Project Member', 'brstone2023@outlook.com');
INSERT INTO `users` VALUES (8, '胡瑞良', 'dev123', '胡瑞良', 'Project Member', 'brstone2023@outlook.com');

-- ----------------------------
-- Table structure for work_assignments
-- ----------------------------
DROP TABLE IF EXISTS `work_assignments`;
CREATE TABLE `work_assignments`  (
  `AssignmentID` int NOT NULL AUTO_INCREMENT,
  `PhaseID` int NOT NULL,
  `TaskCode` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务编号',
  `TaskName` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务名称',
  `AssignedUserID` int NULL DEFAULT NULL COMMENT '负责人',
  `PlannedStart` date NULL DEFAULT NULL,
  `PlannedEnd` date NULL DEFAULT NULL,
  `ActualStart` date NULL DEFAULT NULL,
  `ActualEnd` date NULL DEFAULT NULL,
  `Status` enum('NotStarted','InProgress','Completed','Blocked') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'NotStarted',
  `Description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  PRIMARY KEY (`AssignmentID`) USING BTREE,
  INDEX `FK_wa_phase`(`PhaseID` ASC) USING BTREE,
  CONSTRAINT `FK_wa_phase` FOREIGN KEY (`PhaseID`) REFERENCES `projectphases` (`PhaseID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 10 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '作业分解(WBS)' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of work_assignments
-- ----------------------------
INSERT INTO `work_assignments` VALUES (1, 74, 'PRJ_DL_0010_HIP_T01', '电气柜接线', 4, '2026-03-06', '2026-03-10', '2026-03-06', NULL, 'InProgress', '完成电气柜内部所有接线工作');
INSERT INTO `work_assignments` VALUES (2, 74, 'PRJ_DL_0010_HIP_T02', 'PLC上电测试', 7, '2026-03-11', '2026-03-15', NULL, NULL, 'NotStarted', 'PLC模块上电及通信测试');
INSERT INTO `work_assignments` VALUES (3, 74, 'PRJ_DL_0010_HIP_T03', '传感器点位校对', 4, '2026-03-16', '2026-03-20', NULL, NULL, 'NotStarted', '所有传感器信号点位校对');
INSERT INTO `work_assignments` VALUES (4, 2, 'PRJ_DL_0001_HIP_T01', '机械臂安装调试', 8, '2026-03-04', '2026-03-10', '2026-03-04', NULL, 'InProgress', '血样处理机械臂安装与初步调试');
INSERT INTO `work_assignments` VALUES (5, 2, 'PRJ_DL_0001_HIP_T02', '液路系统上电', 4, '2026-03-11', '2026-03-16', NULL, NULL, 'NotStarted', '液路泵阀模块上电测试');
INSERT INTO `work_assignments` VALUES (6, 19, 'PRJ_DL_0003_ICP_T01', 'PLC程序开发', 7, '2026-03-01', '2026-03-12', NULL, NULL, 'Completed', 'PLC控制逻辑程序开发');
INSERT INTO `work_assignments` VALUES (7, 19, 'PRJ_DL_0003_ICP_T02', 'PLC通信调试', 7, '2026-03-13', '2026-03-20', NULL, NULL, 'NotStarted', '上位机与PLC通信调试');

SET FOREIGN_KEY_CHECKS = 1;
