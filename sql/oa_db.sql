-- MySQL dump 10.13  Distrib 8.0.23, for Win64 (x86_64)
--
-- Host: localhost    Database: oa_db
-- ------------------------------------------------------
-- Server version	8.0.36

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `sys_approval`
--

DROP TABLE IF EXISTS `sys_approval`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_approval` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `title` varchar(255) NOT NULL COMMENT '审批标题',
  `type` varchar(20) NOT NULL COMMENT '审批类型(leave请假/expense报销)',
  `applicant_id` bigint NOT NULL COMMENT '申请人ID',
  `dept_id` bigint DEFAULT NULL COMMENT '所属部门ID',
  `content` text COMMENT '申请内容',
  `reason` varchar(500) DEFAULT NULL COMMENT '申请理由',
  `amount` decimal(10,2) DEFAULT NULL COMMENT '报销金额',
  `start_time` datetime DEFAULT NULL COMMENT '开始时间',
  `end_time` datetime DEFAULT NULL COMMENT '结束时间',
  `days` decimal(5,1) DEFAULT NULL COMMENT '请假天数',
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '状态(0待审批/1通过/2驳回/3撤销)',
  `approver_id` bigint DEFAULT NULL COMMENT '审批人ID',
  `approve_time` datetime DEFAULT NULL COMMENT '审批时间',
  `approve_remark` varchar(500) DEFAULT NULL COMMENT '审批备注',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint NOT NULL DEFAULT '0' COMMENT '删除标志(0存在 1删除)',
  PRIMARY KEY (`id`),
  KEY `idx_applicant` (`applicant_id`),
  KEY `idx_dept` (`dept_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='审批表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_approval`
--

LOCK TABLES `sys_approval` WRITE;
/*!40000 ALTER TABLE `sys_approval` DISABLE KEYS */;
INSERT INTO `sys_approval` VALUES (1,'生病','leave',4,2,NULL,'',NULL,NULL,NULL,NULL,1,4,'2026-07-11 22:20:26','','2026-07-11 21:21:17','2026-07-11 21:21:17',0),(2,'','leave',2,2,NULL,'',NULL,NULL,NULL,NULL,1,4,'2026-07-11 22:19:46','','2026-07-11 21:28:08','2026-07-11 21:28:08',0),(3,'病假','leave',2,2,NULL,'',NULL,NULL,NULL,1.0,1,4,'2026-07-11 22:43:52','ok','2026-07-11 22:43:15','2026-07-11 22:43:15',0);
/*!40000 ALTER TABLE `sys_approval` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_attendance`
--

DROP TABLE IF EXISTS `sys_attendance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_attendance` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `check_date` date NOT NULL COMMENT '打卡日期',
  `check_in_time` datetime DEFAULT NULL COMMENT '上班打卡时间',
  `check_out_time` datetime DEFAULT NULL COMMENT '下班打卡时间',
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '状态(0未打卡/1已打卡/2迟到/3早退/4缺勤)',
  `late_minutes` int DEFAULT '0' COMMENT '迟到分钟数',
  `work_hours` decimal(4,1) DEFAULT NULL COMMENT '工作时长(小时)',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint NOT NULL DEFAULT '0' COMMENT '删除标志(0存在 1删除)',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_date` (`user_id`,`check_date`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='考勤表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_attendance`
--

LOCK TABLES `sys_attendance` WRITE;
/*!40000 ALTER TABLE `sys_attendance` DISABLE KEYS */;
INSERT INTO `sys_attendance` VALUES (1,4,'2026-07-11','2026-07-11 21:20:06','2026-07-11 21:20:08',4,0,0.0,NULL,NULL,0),(2,1,'2026-07-11','2026-07-11 21:22:04','2026-07-11 21:22:13',4,0,0.0,NULL,NULL,0),(3,2,'2026-07-11','2026-07-11 21:27:44','2026-07-11 21:27:45',4,0,0.0,NULL,NULL,0);
/*!40000 ALTER TABLE `sys_attendance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dept`
--

DROP TABLE IF EXISTS `sys_dept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dept` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '部门ID',
  `parent_id` bigint DEFAULT '0' COMMENT '父部门ID',
  `dept_name` varchar(50) NOT NULL COMMENT '部门名称',
  `sort` int DEFAULT '0' COMMENT '排序',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `order_num` int DEFAULT '0' COMMENT '排序号',
  `leader` bigint DEFAULT NULL COMMENT '部门负责人ID',
  `phone` varchar(20) DEFAULT '' COMMENT '部门联系电话',
  `del_flag` tinyint DEFAULT '0' COMMENT '删除标志 (0:未删除, 1:已删除)',
  `status` tinyint DEFAULT '1' COMMENT '状态 (1:启用, 0:停用)',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='部门表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dept`
--

LOCK TABLES `sys_dept` WRITE;
/*!40000 ALTER TABLE `sys_dept` DISABLE KEYS */;
INSERT INTO `sys_dept` VALUES (1,0,'总公司',0,'2026-06-30 11:02:24','2026-07-08 17:50:58',0,NULL,'',0,0),(2,1,'研发部',0,'2026-07-01 10:46:19','2026-07-01 10:46:19',1,NULL,'',0,0),(3,1,'人事部',0,'2026-07-01 10:46:19','2026-07-01 10:46:19',2,NULL,'',0,0),(4,1,'财务部',0,'2026-07-01 10:46:19','2026-07-01 10:46:19',3,NULL,'',0,0);
/*!40000 ALTER TABLE `sys_dept` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_menu`
--

DROP TABLE IF EXISTS `sys_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_menu` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `parent_id` bigint DEFAULT '0' COMMENT '父菜单ID',
  `menu_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '菜单名称',
  `menu_type` tinyint NOT NULL COMMENT '菜单类型(1目录,2菜单,3按钮)',
  `path` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '路由地址',
  `component` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '组件路径',
  `permission` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '权限标识',
  `icon` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT '' COMMENT '图标',
  `order_num` int DEFAULT '0' COMMENT '排序号',
  `status` tinyint DEFAULT '1' COMMENT '状态(1启用,0停用)',
  `del_flag` tinyint DEFAULT '0' COMMENT '删除标志',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_parent_id` (`parent_id`)
) ENGINE=InnoDB AUTO_INCREMENT=234 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='菜单表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_menu`
--

LOCK TABLES `sys_menu` WRITE;
/*!40000 ALTER TABLE `sys_menu` DISABLE KEYS */;
INSERT INTO `sys_menu` VALUES (1,0,'工作台',1,'/dashboard','/dashboard/index','','HomeFilled',1,1,0,'2026-07-08 10:56:16','2026-07-08 10:56:16'),(2,0,'系统管理',1,'/system','','','Setting',2,1,0,'2026-07-08 10:56:16','2026-07-08 10:56:16'),(3,0,'个人中心',2,'/profile','/profile/index','','User',3,1,0,'2026-07-08 10:56:16','2026-07-09 11:07:30'),(8,0,'考勤管理',2,'/attendance','/attendance/index','','Clock',8,1,0,'2026-07-11 13:07:45','2026-07-11 13:16:15'),(9,0,'审批管理',2,'/approval','/approval/index','','DocumentChecked',9,1,0,'2026-07-11 13:07:54','2026-07-11 13:16:15'),(10,0,'公告管理',1,'/notice','/notice/index','','Bell',10,1,0,'2026-07-11 15:47:57','2026-07-11 15:47:57'),(21,2,'用户管理',2,'/system/user','/system/user/index','system:user:list','User',1,1,0,'2026-07-08 10:55:56','2026-07-08 10:55:56'),(22,2,'角色管理',2,'/system/role','/system/role/index','system:role:list','Avatar',2,1,0,'2026-07-08 10:55:56','2026-07-08 10:55:56'),(23,2,'部门管理',2,'/system/dept','/system/dept/index','system:dept:list','OfficeBuilding',3,1,0,'2026-07-08 10:55:56','2026-07-08 10:55:56'),(24,2,'操作日志',2,'/system/operlog','/system/operlog/index','system:operlog:list','Document',4,1,0,'2026-07-08 10:55:56','2026-07-08 10:55:56');
/*!40000 ALTER TABLE `sys_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_notice`
--

DROP TABLE IF EXISTS `sys_notice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_notice` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `title` varchar(255) NOT NULL COMMENT '公告标题',
  `content` text NOT NULL COMMENT '公告内容',
  `type` varchar(20) NOT NULL DEFAULT 'notice' COMMENT '类型(notice公告/alert提醒)',
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '状态(0草稿/1发布)',
  `publish_time` datetime DEFAULT NULL COMMENT '发布时间',
  `create_by` bigint DEFAULT NULL COMMENT '发布人ID',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `del_flag` tinyint NOT NULL DEFAULT '0' COMMENT '删除标志(0存在 1删除)',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='公告表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_notice`
--

LOCK TABLES `sys_notice` WRITE;
/*!40000 ALTER TABLE `sys_notice` DISABLE KEYS */;
INSERT INTO `sys_notice` VALUES (1,'关于2024年春节放假安排的通知','根据国家法定节假日安排，春节放假时间为...','notice',1,'2026-07-11 15:33:51',1,'2026-07-11 15:33:51','2026-07-11 15:33:51',0),(2,'系统升级维护通知','系统将于本周六凌晨2:00-6:00进行升级维护...','notice',1,'2026-07-11 15:33:51',1,'2026-07-11 15:33:51','2026-07-11 15:33:51',0),(3,'新员工入职培训安排','欢迎新同事加入！入职培训安排如下...','notice',1,'2026-07-11 15:33:51',1,'2026-07-11 15:33:51','2026-07-11 15:33:51',0),(4,'关于2025年春节放假安排的通知','根据国家法定节假日安排，春节放假时间为...','notice',1,'2026-07-11 15:34:09',1,'2026-07-11 15:34:09','2026-07-11 15:34:09',0),(5,'系统升级维护通知','系统将于本周六凌晨2:00-6:00进行升级维护...','notice',1,'2026-07-11 15:34:09',1,'2026-07-11 15:34:09','2026-07-11 15:34:09',0),(6,'新员工入职培训安排','欢迎新同事加入！入职培训安排如下...','notice',1,'2026-07-11 15:34:09',1,'2026-07-11 15:34:09','2026-07-11 15:34:09',0);
/*!40000 ALTER TABLE `sys_notice` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_oper_log`
--

DROP TABLE IF EXISTS `sys_oper_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_oper_log` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `title` varchar(50) DEFAULT '' COMMENT '模块标题',
  `business_type` int DEFAULT '0' COMMENT '业务类型',
  `method` varchar(100) DEFAULT '' COMMENT '方法名称',
  `request_method` varchar(10) DEFAULT '' COMMENT '请求方式',
  `oper_user_id` bigint DEFAULT NULL COMMENT '操作用户ID',
  `oper_name` varchar(50) DEFAULT '' COMMENT '操作人员',
  `oper_url` varchar(255) DEFAULT '' COMMENT '请求URL',
  `oper_ip` varchar(50) DEFAULT '' COMMENT '操作IP',
  `oper_param` text COMMENT '请求参数',
  `json_result` text COMMENT '返回参数',
  `status` int DEFAULT '0' COMMENT '操作状态 (0失败, 1成功)',
  `error_msg` varchar(2000) DEFAULT '' COMMENT '错误信息',
  `oper_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `dept_id` bigint DEFAULT NULL COMMENT '部门ID',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=120 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='操作日志记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_oper_log`
--

LOCK TABLES `sys_oper_log` WRITE;
/*!40000 ALTER TABLE `sys_oper_log` DISABLE KEYS */;
INSERT INTO `sys_oper_log` VALUES (1,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkNmE2ZDgxYjZlNmE0ZDNiYjlkMjIzMTlkZTdlZDY4NiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyODk5NjExLCJleHAiOjE3ODI5ODYwMTF9.MvWC0Q3VX7K5YMW11FMEA_JtEkBKprJIOd8th6V36YA\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 17:54:30','2026-07-01 09:54:29','2026-07-01 09:54:29',NULL),(3,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjNjc2ZmJhM2RmMjI0NDQ3YWI2NjM4ZTM0NDUwMzQwMyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyODk5NjcwLCJleHAiOjE3ODI5ODYwNzB9.q-FNx5hwUjlbqPw5DS8ZheVXtavaDRJwOKuhXQvCzwk\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 18:16:40','2026-07-01 10:16:40','2026-07-01 10:16:40',NULL),(7,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyNjE4Yjg4ZWM0MWE0ZmFlYmRiMmI0ZGE5YmIxYTU2OSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyOTAxOTM0LCJleHAiOjE3ODI5ODgzMzR9.ZqKs2p2355RPGYnYFZqZu45O0NUcaBTa7Wt6Jj7N8Fc\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 18:36:01','2026-07-01 10:36:00','2026-07-01 10:36:00',NULL),(8,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','null','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 19:38:38','2026-07-01 11:38:37','2026-07-01 11:38:37',NULL),(9,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhMjQ3MDdjZjMwMGU0NDdmODZlNTA2YTlhMjU0MmUxZCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyOTAyMTYyLCJleHAiOjE3ODI5ODg1NjJ9.SWNUSlo5CYIfwLZD3ZMrGUuC7QGwbCZzkJMHT1DHv4E\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 19:38:48','2026-07-01 11:38:47','2026-07-01 11:38:47',NULL),(10,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI5N2RiZGNmMmU3YWE0ZTQ0YjI5NDI4MDNmYjM2YWMxZSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyOTA2MzUzLCJleHAiOjE3ODI5OTI3NTN9.6JXGgk_3px_MdSbplDOfFZnOzDGNLvU65le5wFJW-Bs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 19:47:45','2026-07-01 11:47:44','2026-07-01 11:47:44',NULL),(11,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI3OTJkMDBiMjcyMTM0NTcyYjI4NjFkZGJmZDNhM2Y4YyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyOTA2NDY3LCJleHAiOjE3ODI5OTI4Njd9.9qsWMA09PJTB5rxQc0eMDGK3MKYSNXvkimqqyxTOlMU\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:11:11','2026-07-03 09:11:11','2026-07-03 09:11:11',NULL),(12,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzNWVjZDM4MmU3YzM0YTM2OTZlMTRmYzg2YTZiMGYzZSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA2OTk3MSwiZXhwIjoxNzgzMTU2MzcxfQ.H8Z-boe5tjL_L4gP17bmqblNWDoVxbTQLvC0Rt1IfJM\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:13:02','2026-07-03 09:13:02','2026-07-03 09:13:02',NULL),(13,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyMTY5NWU0ZmZjOTc0YjhjYTlmODJlYzczZGIyYzI2YyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA2OTk4MywiZXhwIjoxNzgzMTU2MzgzfQ.7KfRnegMf3AP3VTtXrUnDeqjSEVDYjCfoolHNG6cHWs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:17:33','2026-07-03 09:17:32','2026-07-03 09:17:32',NULL),(14,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2ZDkyNWNiNTZkOGU0ZTUyOTIwYjM3MTNlZTMxNmE0YyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MDI1OCwiZXhwIjoxNzgzMTU2NjU4fQ.xBLpKek4WqUtSTKbwnx1RlsNmLlIWNDXAywN0QrVr8k\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:23:38','2026-07-03 09:23:37','2026-07-03 09:23:37',NULL),(15,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjMjE5MDg5N2Q5N2Q0YjliOGUyY2YxMDM1YjliZDE2OSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MDYxOSwiZXhwIjoxNzgzMTU3MDE5fQ.o_L_4nPp0tMUCK_4wzh97mjFPRd9lpjsfmpzxycEa4I\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:26:41','2026-07-03 09:26:40','2026-07-03 09:26:40',NULL),(16,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJiNzBhMTY5NmNlNTQ0M2RhYjdmM2JjNTRkM2ZlOTI1NiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MDgwMiwiZXhwIjoxNzgzMTU3MjAyfQ.n02zj_Odl7WaaEDefEIvJ2h64DF4TSAlit8gYLMi9dY\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:30:08','2026-07-03 09:30:08','2026-07-03 09:30:08',NULL),(17,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI0MTE4MGQ5ODczMTE0YWJiODE1ZDFjYzg2NzcyNDI0MyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MTAwOSwiZXhwIjoxNzgzMTU3NDA5fQ.y9OuMSqLFdwZVIJg8clRypj_vPmsEFFjmHKGYRSd0Lc\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:34:08','2026-07-03 09:34:07','2026-07-03 09:34:07',NULL),(18,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2NGM2OGU3MjU4MWQ0YzVkOTk5ODY1ODUzODhlZTg2OSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MTI1MywiZXhwIjoxNzgzMTU3NjUzfQ.f4aafSmBsauz3smVr9Nmzg-_lQuVZDIbUvNry3-rTpU\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:39:32','2026-07-03 09:39:31','2026-07-03 09:39:31',NULL),(19,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkOGMzMTRiMmJiYjY0NGQ1YTgxYTk1Mjg5MmJjODdkYSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MTU3NywiZXhwIjoxNzgzMTU3OTc3fQ.hMwsEfb5XuXzm5xOzxf6F0MfaWD96rhxzvfRPf-qUyI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:47:51','2026-07-03 09:47:50','2026-07-03 09:47:50',NULL),(22,'用户管理',1,'com.oa.system.service.SysUserServiceImpl.createUser','POST',1,'admin','/system/user','127.0.0.1','{\"id\":null,\"username\":\"yc\",\"password\":\"114514\",\"nickname\":\"kk\",\"email\":null,\"phone\":null,\"deptId\":2,\"status\":0,\"roleIds\":null}',NULL,0,'','2026-07-03 17:50:47','2026-07-03 09:50:46','2026-07-03 09:50:46',NULL),(23,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkNjA3MzBjMTcyZDM0NjBmOGNkNDJhNTBlMmYzZDk2NCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MjA3NCwiZXhwIjoxNzgzMTU4NDc0fQ.gak6RZtEejppu9F2Ldcvs-Ke8tdHrra0sTBf6zJg-hs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:53:23','2026-07-03 09:53:22','2026-07-03 09:53:22',NULL),(24,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkNGNlNjRhM2U2ZDY0YzNmOTI4Mjk4OTc4MTg0YzZjZSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MjQwNSwiZXhwIjoxNzgzMTU4ODA1fQ.vafZUC_POuqSQHg4WnokNhxJi145Qoa4Kb4nKxAK3aI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:54:11','2026-07-03 09:54:11','2026-07-03 09:54:11',NULL),(25,'用户管理',3,'com.oa.system.service.SysUserServiceImpl.deleteUser','DELETE',1,'admin','/system/user/2','127.0.0.1','2',NULL,0,'','2026-07-03 17:55:05','2026-07-03 09:55:04','2026-07-03 09:55:04',NULL),(27,'用户管理',4,'com.oa.system.service.SysUserServiceImpl.assignRoles','PUT',1,'admin','/system/user/roles','127.0.0.1','{\"userId\":2,\"roleIds\":[3]}',NULL,0,'','2026-07-03 18:21:45','2026-07-03 10:21:44','2026-07-03 10:21:44',NULL),(28,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzYmJiNzQ0NDY2NjU0OGU5ODY1ZjcxYzY2NjdjMDRiYyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MjQ3NywiZXhwIjoxNzgzMTU4ODc3fQ.zzhdS1DN6LY83aIJqDyjGD5nUkfcQo2bZUXAZJFH3uA\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 18:22:25','2026-07-03 10:22:25','2026-07-03 10:22:25',NULL),(29,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIxZTdiZTJmODNlMTA0YjVlOWJiZWI5YmE2NzBmMzZlZCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwNzQ0ODksImV4cCI6MTc4MzE2MDg4OX0.0wdmcwqCN6QiycHntBplGFQZqDqIn7P55xGiQgeDPlk\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 18:30:11','2026-07-03 10:30:10','2026-07-03 10:30:10',NULL),(30,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyMTNmZWFlMmZiNWI0MjdhOTY4NGI2MDYxODdkM2JiOSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwNzQ4NDMsImV4cCI6MTc4MzE2MTI0M30.vXQtlVzK1BuYi3HIPef_lAspQ47TmDRqpmQ77s1IbwM\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 18:51:45','2026-07-03 10:51:45','2026-07-03 10:51:45',NULL),(31,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlZGM2YWM2MzNhMjA0NzA2ODFkZjllMGQ3MDZhZmZkZiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwNzY0MzUsImV4cCI6MTc4MzE2MjgzNX0.h3gaVqpoxH7CWb1iM6qZ1wGyTAoyHlZTsT1DQOPOjhI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 21:03:24','2026-07-03 13:03:24','2026-07-03 13:03:24',NULL),(32,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlZmU2OWI4NWI4NjU0ZjRmYjQzODE5YTlmZWZlMWJiOCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwODM4MDUsImV4cCI6MTc4MzE3MDIwNX0.bGx3cE0qYvWkm4RL0UC0253ipcC1sJy31NuPUuVceww\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 21:03:34','2026-07-03 13:03:34','2026-07-03 13:03:34',NULL),(33,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIwYjU3ZjZkZDgwM2Y0YzZmYTJmYWJjMGNjZjU3NTFiNCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwODM4MTgsImV4cCI6MTc4MzE3MDIxOH0.3wEhQGPvD1Liopc6bKcYQjyMLJUEsdasz6pvuK0m2yM\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 21:06:09','2026-07-03 13:06:09','2026-07-03 13:06:09',NULL),(34,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJmMTI1Yzc1ZjMyN2M0ZWE5OGE0ZDBhNzU4N2YzZDY1MiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA4Mzk3MywiZXhwIjoxNzgzMTcwMzczfQ.Lg7eXpJ3lwt4qd9SzrcNqVUs-s9Zhv8ebPDD_3XlYvI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 16:30:45','2026-07-08 08:30:45','2026-07-08 08:30:45',NULL),(35,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJiM2QxODdhYWM2NDY0Mjg3OTI5M2UwYWU0MjI0NGE2ZCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODM0OTk0NDYsImV4cCI6MTc4MzU4NTg0Nn0.887wsbg3SeI13O_B-1QvuTpp53LQ5jP6zOEKyWJevrU\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 16:31:04','2026-07-08 08:31:03','2026-07-08 08:31:03',NULL),(36,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzYTU1MmY1MThmMDU0N2Y3OTI0Y2Q1NzVhZjcxNTFjNiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODM0OTk0NzAsImV4cCI6MTc4MzU4NTg3MH0.2ut1GMkmcQsF4il5vSBZMnujtFiURcqSAFsmLlB6NfQ\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 16:33:12','2026-07-08 08:33:11','2026-07-08 08:33:11',NULL),(37,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','null','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 16:35:52','2026-07-08 08:35:52','2026-07-08 08:35:52',NULL),(38,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI5Y2NlZjIzNzc5YzY0MDgzOWQzYTIyMzdhMzIxODk2ZiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODM1MDAxODYsImV4cCI6MTc4MzU4NjU4Nn0.xK55HdH7eO7zW8qGfdIplRsMO7sZQuGW_EACLUhFkvg\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 16:45:31','2026-07-08 08:45:31','2026-07-08 08:45:31',NULL),(39,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2MDViY2RlNzc2NDE0NTE5OWFkN2VhOTRmNWY1MTU4NSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUwMDMzMiwiZXhwIjoxNzgzNTg2NzMyfQ.U8F6Q53iaCjFRuZTFcy9oT30mYM41XCn-Q65_DBNwCQ\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 16:57:26','2026-07-08 08:57:25','2026-07-08 08:57:25',NULL),(40,'用户管理',2,'com.oa.system.service.SysUserServiceImpl.updateUser','PUT',1,'admin','/system/user','127.0.0.1','{\"id\":2,\"username\":\"yc\",\"password\":\"\",\"nickname\":\"kk\",\"email\":null,\"phone\":null,\"deptId\":2,\"status\":1,\"roleIds\":[3]}',NULL,0,'','2026-07-08 17:05:26','2026-07-08 09:05:25','2026-07-08 09:05:25',NULL),(41,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjYzNjZDk3N2M5MWM0YmRhYjA5MjRiMTBjMmM4Yzk5YSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUwMTA0NiwiZXhwIjoxNzgzNTg3NDQ2fQ.On7lHr4tq6Jl4mfy253SLKApkwWh7584LUgZEp8S6d8\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:05:32','2026-07-08 09:05:32','2026-07-08 09:05:32',NULL),(42,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlMDA2MWViNTI1NTc0MzYxODJhOTNiZWY3ZDAzNDc0ZiIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzUwMTU0NiwiZXhwIjoxNzgzNTg3OTQ2fQ.ZK7MGiPQ8PdUApUJvOeocezM3CAXj78XfciQevgeuWc\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:06:17','2026-07-08 09:06:16','2026-07-08 09:06:16',NULL),(43,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI3M2MwMzdkMjJjMjI0MWViOTUzY2YyOWM3MGFmZWY5NCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUwMTU3OCwiZXhwIjoxNzgzNTg3OTc4fQ.Fm0Z426m1g5gxJn5Zvmw3RSwbgFlUhLsJLJ0Jc4HfsY\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:06:31','2026-07-08 09:06:30','2026-07-08 09:06:30',NULL),(44,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhYmEzOTNlNDMxOTE0ZDY5YjE3YTEwODg5ZmU5ZDg5NyIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzUwMTYxMCwiZXhwIjoxNzgzNTg4MDEwfQ.sROCbw5Wt6ksZgva18SvVJOpGglLvJM6KVhyaslztnw\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:14:45','2026-07-08 09:14:44','2026-07-08 09:14:44',NULL),(45,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJiMzU3YTY3NWYyODU0OTJlOGZhNzUwMzhjYzA5NTUyNyIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzUwMjA5NiwiZXhwIjoxNzgzNTg4NDk2fQ.d6hOm2chCSvAkYY4fkNzBQ_hGQ3Xpv5A31gVc9vwyuI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:15:33','2026-07-08 09:15:32','2026-07-08 09:15:32',NULL),(46,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlODZkZTJjYjJmN2I0YzJmOTM2OTE0YmZiYjRiMzgzMSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUwMjEzNCwiZXhwIjoxNzgzNTg4NTM0fQ.IuiWsNnYzDsajUIq3EEkPLoEa8n4VQiTNELRFa5K3aY\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:16:00','2026-07-08 09:15:59','2026-07-08 09:15:59',NULL),(47,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlMGUyYTlhMWFlNzg0MDcxYWI3Yjk5YWViNDBlYTI4MiIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzUwMjE2OCwiZXhwIjoxNzgzNTg4NTY4fQ.OwbkaK1XHYz2pNCjVxS4WDfiQ0tNVEa8IoOJ0BivgJI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:17:16','2026-07-08 09:17:15','2026-07-08 09:17:15',NULL),(48,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjMTEzMGYzNjE5MzA0Njk1ODVlOGMwYjUzZDhhZGY2MCIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzUwMjI0NCwiZXhwIjoxNzgzNTg4NjQ0fQ.bYamnOYIth_Pqoa5fT9SBzCPEHdNcnFknQ139pXnwwY\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:18:29','2026-07-08 09:18:28','2026-07-08 09:18:28',NULL),(49,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJiNmRmZjUwOTVlZDU0Yzg1ODBjMTE5MzAzOTgyMTkxYiIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzUwMjMzNSwiZXhwIjoxNzgzNTg4NzM1fQ.UffpwhWPV8fRIFSlbovqupIoJ9Wk7J_KLUADGmNyX8A\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:19:09','2026-07-08 09:19:09','2026-07-08 09:19:09',NULL),(50,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2ZmY2MjM2NTI3Yzg0N2FjYmIzNTY4N2M4MThiODczYiIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzUwMjM1NywiZXhwIjoxNzgzNTg4NzU3fQ.RUKmDn2OFf_u3IGxW7cW7EqPE2mz3wH66wNG_wUMmb4\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:20:34','2026-07-08 09:20:33','2026-07-08 09:20:33',NULL),(51,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJmN2UwZGE4ZDIzM2M0YjUxYWRmYjMwMDRiYzY3Yjc5ZSIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzUwMjQ0NCwiZXhwIjoxNzgzNTg4ODQ0fQ.U-DmaQobmKQUV2oSWmiilfallqsGLau914LuUpsEfG0\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:21:08','2026-07-08 09:21:08','2026-07-08 09:21:08',NULL),(52,'用户管理',4,'com.oa.system.service.SysUserServiceImpl.assignRoles','PUT',1,'admin','/system/user/roles','127.0.0.1','{\"userId\":2,\"roleIds\":[3]}',NULL,0,'','2026-07-08 17:21:17','2026-07-08 09:21:17','2026-07-08 09:21:17',NULL),(53,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":1,\"roleName\":\"超级管理员\",\"roleKey\":\"admin\",\"status\":1}',NULL,0,'','2026-07-08 17:21:28','2026-07-08 09:21:28','2026-07-08 09:21:28',NULL),(54,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":2,\"roleName\":\"部门经理\",\"roleKey\":\"manager\",\"status\":1}',NULL,0,'','2026-07-08 17:21:41','2026-07-08 09:21:41','2026-07-08 09:21:41',NULL),(55,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":3,\"roleName\":\"普通员工\",\"roleKey\":\"employee\",\"status\":1}',NULL,0,'','2026-07-08 17:21:45','2026-07-08 09:21:44','2026-07-08 09:21:44',NULL),(56,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyNWZhNTg0ZWIxNWE0OThlODc0MmM0YWQ0MGU3ZTQ1OCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUwMjQ2OSwiZXhwIjoxNzgzNTg4ODY5fQ.X2d_L07Hna046VAj_6MTsQnlumVuJLGCxy1LEi8GKN0\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:22:38','2026-07-08 09:22:37','2026-07-08 09:22:37',NULL),(57,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyNDUyNTIyM2ZjZDc0NWYxYWNhMzNlZWQwY2JlM2M1OCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODM1MDI2OTMsImV4cCI6MTc4MzU4OTA5M30.0iM5ryfh8gQ4lb8KTTL2p8j4_lkCXf70_zVPWkHaCMQ\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:25:06','2026-07-08 09:25:05','2026-07-08 09:25:05',NULL),(58,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzNjc0MjExYzY4Njk0ZjdmYjM3MTJmMzFhODRkZjNmNiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODM1MDI3MDYsImV4cCI6MTc4MzU4OTEwNn0.mod7sHHHjjFxKeAL-T6AQMFBnmFxiuOosycuGIakYyo\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:27:19','2026-07-08 09:27:18','2026-07-08 09:27:18',NULL),(59,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2NWE3M2ZkN2M3OTI0MzJhOGYwMzVkYjIyNTE4YzEwMiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUwMjk5OSwiZXhwIjoxNzgzNTg5Mzk5fQ.S9MSWBDjgl70dq1mCtBYWsOQj3jaVKkPqYHLTjomk54\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:36:58','2026-07-08 09:36:58','2026-07-08 09:36:58',NULL),(60,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI1YmJiMTRiNzZlOWU0ZGI5YjI1NDZmZDY4YjI2ZmU1NCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODM1MDM0MTksImV4cCI6MTc4MzU4OTgxOX0.DSY7lQPTcFHkR42i_5efwNt3juyYA_BoSckbNLFitqI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:40:53','2026-07-08 09:40:53','2026-07-08 09:40:53',NULL),(61,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":1,\"roleName\":\"超级管理员\",\"roleKey\":\"admin\",\"status\":1}',NULL,0,'','2026-07-08 17:41:10','2026-07-08 09:41:09','2026-07-08 09:41:09',NULL),(62,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":2,\"roleName\":\"部门经理\",\"roleKey\":\"manager\",\"status\":1}',NULL,0,'','2026-07-08 17:41:45','2026-07-08 09:41:44','2026-07-08 09:41:44',NULL),(63,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":3,\"roleName\":\"普通员工\",\"roleKey\":\"employee\",\"status\":1}',NULL,0,'','2026-07-08 17:43:56','2026-07-08 09:43:55','2026-07-08 09:43:55',NULL),(64,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":1,\"roleName\":\"超级管理员\",\"roleKey\":\"admin\",\"status\":0}',NULL,0,'','2026-07-08 17:50:46','2026-07-08 09:50:46','2026-07-08 09:50:46',NULL),(65,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":2,\"roleName\":\"部门经理\",\"roleKey\":\"manager\",\"status\":0}',NULL,0,'','2026-07-08 17:50:49','2026-07-08 09:50:48','2026-07-08 09:50:48',NULL),(66,'角色管理',2,'com.oa.system.service.SysRoleService.updateRole','PUT',1,'admin','/system/role','127.0.0.1','{\"id\":3,\"roleName\":\"普通员工\",\"roleKey\":\"employee\",\"status\":0}',NULL,0,'','2026-07-08 17:50:51','2026-07-08 09:50:51','2026-07-08 09:50:51',NULL),(67,'部门管理',2,'com.oa.system.service.SysDeptServiceImpl.updateDept','PUT',1,'admin','/system/dept','127.0.0.1','{\"id\":1,\"deptName\":\"总公司\",\"parentId\":0,\"orderNum\":0,\"leader\":null,\"phone\":\"\",\"status\":1}',NULL,0,'','2026-07-08 17:50:58','2026-07-08 09:50:58','2026-07-08 09:50:58',NULL),(68,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhMzkwNjM0YzU1ZWU0MzBkYmNhMzhiYTgzMzE2Mzk1MyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUwMzY1NCwiZXhwIjoxNzgzNTkwMDU0fQ.0h2h9Vdpm2cLFIYZxUMu1CmuSO2NiNLu9dXPXSsMydY\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:55:54','2026-07-08 09:55:53','2026-07-08 09:55:53',NULL),(69,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlNWM0YzM0YzFlMTQ0Y2Q1OTZlNTQ4NzY0YWQ0ZThiNCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUwNDU1NSwiZXhwIjoxNzgzNTkwOTU1fQ.OrW1ETlSPDR1TqD8PKhyjU-WSn9ScfClKj5Z2_jQndc\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 17:57:32','2026-07-08 09:57:31','2026-07-08 09:57:31',NULL),(70,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI0NDkxMzgxZmI4N2E0NTcwODJlZWJmMTlmNWFhZGQ3MiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUxMDM4MSwiZXhwIjoxNzgzNTk2NzgxfQ.lqAU16nJ-Vx_znl7UfjpdUhf6CS468Xfoz5PTKZYCL0\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 19:37:45','2026-07-08 11:37:44','2026-07-08 11:37:44',NULL),(71,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkOWY4OTE4YmFjNzA0MmFiYmJjNDZiODZmMjExMDIyNiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUxMDY2NSwiZXhwIjoxNzgzNTk3MDY1fQ.Y-m5Mmvy_jdgx7qG543XtS3PGP1J24o5NH02ND9z_WI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 19:50:13','2026-07-08 11:50:12','2026-07-08 11:50:12',NULL),(72,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI3OThmZmYzOGQ3ZjE0YjNlOTAzNmI3OTNlN2MxYTkzZiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUxMTQxMywiZXhwIjoxNzgzNTk3ODEzfQ.RQoGhJGuDRhB76HxbaliB89A3jCb2gS6ZKa7UK9wXjE\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 20:05:14','2026-07-08 12:05:13','2026-07-08 12:05:13',NULL),(73,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlNTI0N2M0M2I1MGE0ZTU4ODNkMjczMjUxNGI3MTE0NyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUxMjMxNSwiZXhwIjoxNzgzNTk4NzE1fQ.NADhtvcB_jCV89rDgbica_kybTQWP4WegikeHsSiZ1o\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 20:21:44','2026-07-08 12:21:43','2026-07-08 12:21:43',NULL),(74,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIwYTNiMzA0OWFlMGY0ZTk3OGZkNGVmYWU1OWIwMDVlZiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzUxMzMwNSwiZXhwIjoxNzgzNTk5NzA1fQ.ToDp-dNU4XC9D113LCcB8WNQ1xRjqM7lsfsLz6mkKOI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 20:25:32','2026-07-08 12:25:32','2026-07-08 12:25:32',NULL),(75,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','null','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-08 20:30:47','2026-07-08 12:30:46','2026-07-08 12:30:46',NULL),(76,'用户管理',4,'com.oa.system.service.SysUserServiceImpl.assignRoles','PUT',1,'admin','/system/user/roles','127.0.0.1','{\"userId\":2,\"roleIds\":[3,2]}',NULL,0,'','2026-07-09 19:08:18','2026-07-09 11:08:18','2026-07-09 11:08:18',NULL),(77,'用户管理',4,'com.oa.system.service.SysUserServiceImpl.assignRoles','PUT',1,'admin','/system/user/roles','127.0.0.1','{\"userId\":2,\"roleIds\":[3]}',NULL,0,'','2026-07-09 19:08:22','2026-07-09 11:08:22','2026-07-09 11:08:22',NULL),(78,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIxZWJmMjI0ZTFiMjk0MDdkYjAxY2QwNmQ2NTMzNDEyMyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzU5NTE0OSwiZXhwIjoxNzgzNjgxNTQ5fQ.ajeJ8IiYENccLcZmp8WnWSSD6Vo4GOf2Bfxkv0DtbDo\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-09 19:08:29','2026-07-09 11:08:28','2026-07-09 11:08:28',NULL),(79,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkOTFkZTM0YzEwMGM0YTliOGVmNTU5NDMwMTJmOGE3NyIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4MzU5NTMxNywiZXhwIjoxNzgzNjgxNzE3fQ.ke6xEud-I6Xfvd5xOt2MD5DquB5N7iEuJUZzEnmgmXo\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-09 19:11:31','2026-07-09 11:11:30','2026-07-09 11:11:30',NULL),(80,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIxZmUxYjk0MzE0Y2M0MTYxYmQzNmJiOTU2ZjE3MmFkOSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3MDY0MiwiZXhwIjoxNzgzODU3MDQyfQ.TIjy1BOU42Lpe1_6xINZPw4lo9a5v-x6_0lakRDSwIU\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 19:52:59','2026-07-11 11:52:59','2026-07-11 11:52:59',NULL),(81,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJiMTQ4NDEyMDQyNDU0OWQzYTcyMjhjODYxMTE3YzdiOSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3MTEzNiwiZXhwIjoxNzgzODU3NTM2fQ.drzjBsKTGtijVJwqx3qqtjX1HuhJtIyG3e5eC6Utm7E\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 19:59:21','2026-07-11 11:59:21','2026-07-11 11:59:21',NULL),(82,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2NjNhNTdmYTQ3MjE0OTIzYWJlY2YyYTM5ZDU0YmNlNSIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc3MTE3MSwiZXhwIjoxNzgzODU3NTcxfQ.fKvuvmta9i_lr9JwlsW4IMTtYDE3H2EXRCFtiiQD3Vs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 19:59:45','2026-07-11 11:59:44','2026-07-11 11:59:44',NULL),(83,'用户管理',2,'com.oa.system.service.SysUserServiceImpl.updateUser','PUT',1,'admin','/system/user','127.0.0.1','{\"id\":2,\"username\":\"yc\",\"password\":\"114514\",\"nickname\":\"yc\",\"email\":null,\"phone\":null,\"deptId\":2,\"status\":1,\"roleIds\":[3]}',NULL,0,'','2026-07-11 20:00:03','2026-07-11 12:00:03','2026-07-11 12:00:03',NULL),(84,'用户管理',1,'com.oa.system.service.SysUserServiceImpl.createUser','POST',1,'admin','/system/user','127.0.0.1','{\"id\":null,\"username\":\"sw\",\"password\":\"\",\"nickname\":\"sw\",\"email\":null,\"phone\":null,\"deptId\":2,\"status\":1,\"roleIds\":[3]}',NULL,0,'','2026-07-11 20:00:25','2026-07-11 12:00:25','2026-07-11 12:00:25',NULL),(85,'用户管理',4,'com.oa.system.service.SysUserServiceImpl.assignRoles','PUT',1,'admin','/system/user/roles','127.0.0.1','{\"userId\":4,\"roleIds\":[2]}',NULL,0,'','2026-07-11 20:00:35','2026-07-11 12:00:35','2026-07-11 12:00:35',NULL),(86,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI1MjJjODRiNWU4Njg0Y2YzYjI2YTg2OTQ4NDRmMDE4NSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3MTE4NiwiZXhwIjoxNzgzODU3NTg2fQ.Bj3W2yr3A2YbNBCT239Z1f848XgECM8mhjM8fK8lNOg\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:00:40','2026-07-11 12:00:40','2026-07-11 12:00:40',NULL),(87,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI3MWZjODgzNmIxZjM0MWYxYTg4YWQ5ODFlZjM0YTY3YSIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzcxMjQ4LCJleHAiOjE3ODM4NTc2NDh9.cxadfxDVlkc7vZKmvx_B76H8kk5Lu3wlNfaP2_Dnlp8\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:00:59','2026-07-11 12:00:58','2026-07-11 12:00:58',NULL),(88,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkMjlhOTI3MzdhOGQ0ZDgzYjMxOTVmYmRmYzcyOWUxNiIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzcxNTU5LCJleHAiOjE3ODM4NTc5NTl9.uFI3xkEZNIB1P-0Hklf51iyo1PwsljYGz5Ifxt-_CkA\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:06:31','2026-07-11 12:06:30','2026-07-11 12:06:30',NULL),(89,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyYTY0ZDRkZTFlNGM0YmM4OWFmMDhlOWY2MzM3YzM2MCIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc3MTYwMSwiZXhwIjoxNzgzODU4MDAxfQ.GnW1TMbL3G6_Ik-DxbjZgxDBltPYThmPAYGWmp8YccU\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:07:20','2026-07-11 12:07:20','2026-07-11 12:07:20',NULL),(90,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjMTFlMjkxNmY5M2I0YjM1YjhlN2YwMDk0ZGI1N2E3YSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3MTY0MSwiZXhwIjoxNzgzODU4MDQxfQ.5FJTMN13EaNn1MnW4ThgTTAFK9-UFEf9ce6xkt0kiSs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:07:42','2026-07-11 12:07:41','2026-07-11 12:07:41',NULL),(91,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJmZjIyZjAyYTgyZWQ0NTFkODRmMzZhNDc4OTY4YjhiMyIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzcxNjY2LCJleHAiOjE3ODM4NTgwNjZ9.vg7_CWxmWKqS0udbu3--sd-7iETgZZkyRwoOts3GA0A\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:08:43','2026-07-11 12:08:43','2026-07-11 12:08:43',NULL),(92,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2MGNhZjRkMDVkNTU0MDBhYWFkMzQ0ZGFlZDFmNjlkMyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3MjE0MiwiZXhwIjoxNzgzODU4NTQyfQ.k7sat6QjRIMm4cgw0CgGcSTUceOoLyJNgIN4FfSAZeg\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:15:50','2026-07-11 12:15:49','2026-07-11 12:15:49',NULL),(93,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI4Y2UyNWJiNjE5NDQ0ZjVjYTUwNjlmMDViOTU1YWM1NyIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzcyNTA4LCJleHAiOjE3ODM4NTg5MDh9.Zb3Z0I49EtAC8u1TshF2Fj8ESr9NgBWj-L-dWxkz-bA\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:21:54','2026-07-11 12:21:53','2026-07-11 12:21:53',2),(94,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkZTQ2NmYyNzYzOTc0MGI1YTZkNmE1YjYwYmM4ZjM0NiIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc3MjUyMiwiZXhwIjoxNzgzODU4OTIyfQ.SGGdZ9s2Ka-26W7BEQAOaKkiZVht1c81s5OPx0_j-Ss\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 20:24:53','2026-07-11 12:24:53','2026-07-11 12:24:53',2),(95,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlOWQ1YTIyNjFjMWY0ZmM1YTdkNjJhNWE1NDQwYzBkOCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3NDg4NCwiZXhwIjoxNzgzODYxMjg0fQ.ec5r8bBu7xF-2V7PPbOyVX8IIi2lKngk3Ew1spOGcGE\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:01:43','2026-07-11 13:01:43','2026-07-11 13:01:43',1),(96,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlNDNjZTkzOTBhYzU0NTA4YWE5MTA0NGU5MzA0N2QwNSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3NTg4OCwiZXhwIjoxNzgzODYyMjg4fQ.BULoNAnYcC9zw0Kfzfi_mT_jeMXSsXETrGMVRnx_pL4\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:18:18','2026-07-11 13:18:17','2026-07-11 13:18:17',1),(97,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIwZmQyN2UxMmYxMjI0OWI3OTUzNzEzYmJhOTdhMTQ1NiIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzc1OTAyLCJleHAiOjE3ODM4NjIzMDJ9.xmuuaKZYCdOc2I1kqnp-xvioqhnFV9lPMAcQV8Kjb3Y\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:20:33','2026-07-11 13:20:33','2026-07-11 13:20:33',2),(98,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhMzdiMDlhMTZmYTc0NzU4YTk0NmE0NzkxYTE1NWQ1OCIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc3NjAzOCwiZXhwIjoxNzgzODYyNDM4fQ.8iMomfaNDGFIZLTMWiMJi7rkMJ9s43BiKTJRj-DNIEw\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:20:52','2026-07-11 13:20:52','2026-07-11 13:20:52',2),(99,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhYzI2YzRiOTY3ODY0N2E1YWE1MzIzMTZhMjY1NGY3NCIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzc2MDU1LCJleHAiOjE3ODM4NjI0NTV9._c_X_8za3_ThZWcUbpTfNOiAgUflHGia7Ll_ur5BbfM\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:21:26','2026-07-11 13:21:25','2026-07-11 13:21:25',2),(100,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhYTM5YjkzOTJjOGQ0YTkzOGY0YTgzYjI0M2RkNzM5ZiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3NjA4NywiZXhwIjoxNzgzODYyNDg3fQ.oU9SJDGNvKj3gf-5yo4W1ei1CMfZDjClRt8a_HpLl-s\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:22:19','2026-07-11 13:22:19','2026-07-11 13:22:19',1),(101,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzYTMwYWU1N2U4ODk0N2RkYWI5MzliNjYzNDU2YjNhNyIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc3NjE0MywiZXhwIjoxNzgzODYyNTQzfQ.6FiH-9FI9aoC8W_efpJQFlGO_gxbgx39gSkr-OAJAEs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:28:35','2026-07-11 13:28:35','2026-07-11 13:28:35',2),(102,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJiMzdiMjc3NjQwYjM0NDU1OTEyZTJlM2RiMTA5ZTMwNyIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzc2NTE5LCJleHAiOjE3ODM4NjI5MTl9.SNxBCYfpdPoQB4ENL2m_PZdqyVYquyEPNgfmIjYCoBY\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:29:12','2026-07-11 13:29:12','2026-07-11 13:29:12',2),(103,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI5YzI0MTY3MTBiYWY0OGVkOTEyMzc1MmM5M2U0YTY4OCIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc3NjU1NiwiZXhwIjoxNzgzODYyOTU2fQ.v1OZEJLHtj25OIj28g1FPqrmubP2gdWKYtQCH3rOICw\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 21:29:29','2026-07-11 13:29:29','2026-07-11 13:29:29',2),(104,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI5MjMzODhiZjkzZjk0MGM4YWYwZWI2YmZmMDliZmI4NiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3ODczMywiZXhwIjoxNzgzODY1MTMzfQ.dr-XgPFThxtJ35e6V3KKG08dJZ7nby7Njj2eus5ZKh4\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:05:44','2026-07-11 14:05:44','2026-07-11 14:05:44',1),(105,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI5ZWMyMWM1ZGY4MTc0ZmM3YmZiMGQ4NzIyZGEyMWU5OSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc3OTU1MiwiZXhwIjoxNzgzODY1OTUyfQ.WcKw___p_t6TyeYvyUsNZUrNB31ifRaMDr-mO-DZHtY\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:19:26','2026-07-11 14:19:25','2026-07-11 14:19:25',1),(106,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2YzM5OTAzNTQzOWE0MzU4YTdmZWMxNzIzMmYyMjBjZCIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzc5NTY4LCJleHAiOjE3ODM4NjU5Njh9.rTfqAVk3hsHO3fFXj-hzyFghxA7dG_orEnCBxcjkV4o\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:19:50','2026-07-11 14:19:49','2026-07-11 14:19:49',2),(107,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyNDI1MjQyMzU3ZGE0YzZiYWRhZTM2ODRiZWI0MGRhZCIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc3OTU5MywiZXhwIjoxNzgzODY1OTkzfQ.xwHJE8hz1RiWlD950wn-pTkXk54eN63sG2G4xqPyLfM\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:20:07','2026-07-11 14:20:06','2026-07-11 14:20:06',2),(108,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2MmYyYTViZjBlZmE0OTI1OGMwZDdmZTc1ODRhMGQ2ZCIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzc5NjA5LCJleHAiOjE3ODM4NjYwMDl9.9MK9Jw-YPoiHxORb1WbG5f1lSKMa9_3GqlcAMSbGviU\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:20:29','2026-07-11 14:20:29','2026-07-11 14:20:29',2),(109,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIxNzFlZmQxMzFkOTQ0Y2MwYjVlNTI3NDQ2ZGZmMDFkZiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc4MDkyNywiZXhwIjoxNzgzODY3MzI3fQ.Mc_QGqBuzTThfRCNqLD8x3LCv3sQHeAqXbYyoKy2D_k\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:42:27','2026-07-11 14:42:26','2026-07-11 14:42:26',1),(110,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjNGUxN2E3OGZiNmY0ZjdjOGQwOThjNWJjNTg1NjZjZSIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzgwOTUwLCJleHAiOjE3ODM4NjczNTB9.s8QniOQN5qW2Zy4t424GkXoALlH7Ee6Zg2LnKuc7qt0\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:42:44','2026-07-11 14:42:44','2026-07-11 14:42:44',2),(111,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI3ZTRjNTI1NWU3MzY0MGJjODllOWFjYTY5NTI1MDY5YiIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc4MDk2NywiZXhwIjoxNzgzODY3MzY3fQ.A3Aqv46fx5qseOh3_rfB5c_f5YP2gAIrHOtcCBgzNXI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:43:22','2026-07-11 14:43:22','2026-07-11 14:43:22',2),(112,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJiZGYxOGUxMDdmNzA0NzEwOTk0YmFiODk0NjM3YTAxZCIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzgxMDA2LCJleHAiOjE3ODM4Njc0MDZ9.op3oZF4lGV9ZoCBWWtdFZ8y20khyCr5yeJUKWgevLT8\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:44:05','2026-07-11 14:44:04','2026-07-11 14:44:04',2),(113,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlZDkzOTFkMWI2OTE0MTkyOWIxMzU2OGNjZDNiNzJiZiIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc4MTA0OSwiZXhwIjoxNzgzODY3NDQ5fQ.yPnymkIs5TUdSaZsIrVL9T81ep4KeU0iFMpsj8HSleo\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:44:45','2026-07-11 14:44:44','2026-07-11 14:44:44',2),(114,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhOTRmYTczNjYxZWQ0MWNhODZiZjM5YjI1MjdhM2JiMyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc4MTA4NiwiZXhwIjoxNzgzODY3NDg2fQ.ZG-re7_N1dRPAybB7xQkjp3wGkY80Mn9_Z96rRkg_XI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:52:25','2026-07-11 14:52:25','2026-07-11 14:52:25',1),(115,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI0MjMyNmNhMzUxMTk0OTllYmQxZGJkNGZiOTg5ZGYzYiIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzgxNTQ3LCJleHAiOjE3ODM4Njc5NDd9.IUZIrTzXY1TH773b66Euf66FoarPiOACF6ujnz5bizE\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:52:34','2026-07-11 14:52:34','2026-07-11 14:52:34',2),(116,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',2,'yc','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIxZjU0M2FjOGMzNWM0YmYyYTdhYzdkN2QzZDQxZDc2NCIsInN1YiI6IjIiLCJ1c2VybmFtZSI6InljIiwicm9sZXMiOiJlbXBsb3llZSIsImlhdCI6MTc4Mzc4MTU1NywiZXhwIjoxNzgzODY3OTU3fQ.HHsrxbdbW9_cz_B6EgLb6LGP9EkURFGD04nTw19KCtE\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 22:58:03','2026-07-11 14:58:02','2026-07-11 14:58:02',2),(117,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyOGU5ODliYmM2NGQ0OGY5OWRkY2U3ZWI4MTJhMDRmMSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc4MzM3OCwiZXhwIjoxNzgzODY5Nzc4fQ.dSVYcXyteSjZJlV7K0Wl0L34Dd_hxWlJYbIfh00cqHc\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 23:43:35','2026-07-11 15:43:34','2026-07-11 15:43:34',1),(118,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI0MDU3M2E5ZWJhODM0ODI3YjQ0ZTE0YzM5ZmRkNWNjMSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4Mzc4NTIwMCwiZXhwIjoxNzgzODcxNjAwfQ.t_2Dxod1qHCkUd1QWXL9RRHffiMcAXiYQX08oMrqFpc\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 23:53:29','2026-07-11 15:53:28','2026-07-11 15:53:28',1),(119,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',4,'sw','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhYmE5YzQ2ZmNhYWM0YTIzOTY3ODRkZDA1YWZlYTMyOSIsInN1YiI6IjQiLCJ1c2VybmFtZSI6InN3Iiwicm9sZXMiOiJtYW5hZ2VyIiwiaWF0IjoxNzgzNzg1MjEyLCJleHAiOjE3ODM4NzE2MTJ9.A79gbg9hR0pqhQRUn5Pi_9Pm920NZiqTxfs0Ot54t8s\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-11 23:53:51','2026-07-11 15:53:51','2026-07-11 15:53:51',2);
/*!40000 ALTER TABLE `sys_oper_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_role`
--

DROP TABLE IF EXISTS `sys_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(50) NOT NULL COMMENT '角色名称',
  `role_key` varchar(50) NOT NULL COMMENT '角色权限标识',
  `status` tinyint DEFAULT '1' COMMENT '状态 (1:启用, 0:停用)',
  `del_flag` tinyint DEFAULT '0' COMMENT '删除标志 (0:未删除, 1:已删除)',
  `role_code` varchar(50) NOT NULL COMMENT '角色标识',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `order_num` int DEFAULT '0' COMMENT '显示顺序',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_role`
--

LOCK TABLES `sys_role` WRITE;
/*!40000 ALTER TABLE `sys_role` DISABLE KEYS */;
INSERT INTO `sys_role` VALUES (1,'超级管理员','admin',0,0,'admin','2026-06-30 11:02:18','2026-07-08 17:50:46',0),(2,'部门经理','manager',0,0,'manager','2026-07-03 10:21:31','2026-07-08 17:50:49',1),(3,'普通员工','employee',0,0,'employee','2026-07-03 10:21:31','2026-07-08 17:50:51',2);
/*!40000 ALTER TABLE `sys_role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_role_menu`
--

DROP TABLE IF EXISTS `sys_role_menu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role_menu` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '关联ID',
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_menu` (`role_id`,`menu_id`)
) ENGINE=InnoDB AUTO_INCREMENT=78 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色菜单关联表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_role_menu`
--

LOCK TABLES `sys_role_menu` WRITE;
/*!40000 ALTER TABLE `sys_role_menu` DISABLE KEYS */;
INSERT INTO `sys_role_menu` VALUES (52,1,1),(53,1,2),(54,1,3),(65,1,8),(66,1,9),(75,1,10),(55,1,21),(56,1,22),(57,1,23),(58,1,24),(61,2,1),(62,2,3),(67,2,8),(68,2,9),(76,2,10),(63,3,1),(64,3,3),(73,3,8),(74,3,9),(77,3,10);
/*!40000 ALTER TABLE `sys_role_menu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_user`
--

DROP TABLE IF EXISTS `sys_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `dept_id` bigint DEFAULT NULL COMMENT '所属部门',
  `username` varchar(50) NOT NULL COMMENT '账号',
  `password` varchar(100) NOT NULL COMMENT '密码',
  `real_name` varchar(50) DEFAULT NULL COMMENT '真实姓名',
  `email` varchar(100) DEFAULT NULL COMMENT '邮箱',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `status` tinyint DEFAULT '1' COMMENT '状态 1正常 0禁用',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP,
  `nickname` varchar(50) DEFAULT NULL COMMENT '用户昵称',
  `del_flag` tinyint(1) DEFAULT '0' COMMENT '删除标志(0-正常,1-删除)',
  `avatar` varchar(255) DEFAULT NULL COMMENT '头像URL',
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user`
--

LOCK TABLES `sys_user` WRITE;
/*!40000 ALTER TABLE `sys_user` DISABLE KEYS */;
INSERT INTO `sys_user` VALUES (1,1,'admin','$2a$12$LpiMkqLCvUUop8Z36iypUuQyP.X7mPAHAUpF3ozDuL6TPki/khfji','系统管理员',NULL,NULL,1,'2026-06-30 11:02:30','2026-06-30 11:02:30',NULL,0,NULL),(2,2,'yc','$2a$10$OlidPtK8uRSs/4uj4mM/X.eFdNcwrI/fQyamKDdwEzUsvfOOmN32C',NULL,NULL,NULL,1,'2026-07-03 17:50:47','2026-07-11 20:22:17','yc',0,NULL),(4,2,'sw','$2a$10$w6masLQOpQDaWOGTTDPT8eRIEgymSrGJ24a..Z2OFwFVNLff/nbRi',NULL,NULL,NULL,1,'2026-07-11 20:00:25','2026-07-11 20:00:25','sw',0,NULL);
/*!40000 ALTER TABLE `sys_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_user_role`
--

DROP TABLE IF EXISTS `sys_user_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user_role` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `role_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_role` (`user_id`,`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户角色关联';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user_role`
--

LOCK TABLES `sys_user_role` WRITE;
/*!40000 ALTER TABLE `sys_user_role` DISABLE KEYS */;
INSERT INTO `sys_user_role` VALUES (1,1,1),(18,2,3),(20,4,2);
/*!40000 ALTER TABLE `sys_user_role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'oa_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-07-12  0:23:41
