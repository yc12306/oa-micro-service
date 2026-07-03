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
INSERT INTO `sys_dept` VALUES (1,0,'总公司',0,'2026-06-30 11:02:24','2026-06-30 11:02:24',0,NULL,'',0,0),(2,1,'研发部',0,'2026-07-01 10:46:19','2026-07-01 10:46:19',1,NULL,'',0,0),(3,1,'人事部',0,'2026-07-01 10:46:19','2026-07-01 10:46:19',2,NULL,'',0,0),(4,1,'财务部',0,'2026-07-01 10:46:19','2026-07-01 10:46:19',3,NULL,'',0,0);
/*!40000 ALTER TABLE `sys_dept` ENABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='操作日志记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_oper_log`
--

LOCK TABLES `sys_oper_log` WRITE;
/*!40000 ALTER TABLE `sys_oper_log` DISABLE KEYS */;
INSERT INTO `sys_oper_log` VALUES (1,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkNmE2ZDgxYjZlNmE0ZDNiYjlkMjIzMTlkZTdlZDY4NiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyODk5NjExLCJleHAiOjE3ODI5ODYwMTF9.MvWC0Q3VX7K5YMW11FMEA_JtEkBKprJIOd8th6V36YA\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 17:54:30','2026-07-01 09:54:29','2026-07-01 09:54:29',NULL),(3,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjNjc2ZmJhM2RmMjI0NDQ3YWI2NjM4ZTM0NDUwMzQwMyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyODk5NjcwLCJleHAiOjE3ODI5ODYwNzB9.q-FNx5hwUjlbqPw5DS8ZheVXtavaDRJwOKuhXQvCzwk\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 18:16:40','2026-07-01 10:16:40','2026-07-01 10:16:40',NULL),(7,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyNjE4Yjg4ZWM0MWE0ZmFlYmRiMmI0ZGE5YmIxYTU2OSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyOTAxOTM0LCJleHAiOjE3ODI5ODgzMzR9.ZqKs2p2355RPGYnYFZqZu45O0NUcaBTa7Wt6Jj7N8Fc\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 18:36:01','2026-07-01 10:36:00','2026-07-01 10:36:00',NULL),(8,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','null','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 19:38:38','2026-07-01 11:38:37','2026-07-01 11:38:37',NULL),(9,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJhMjQ3MDdjZjMwMGU0NDdmODZlNTA2YTlhMjU0MmUxZCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyOTAyMTYyLCJleHAiOjE3ODI5ODg1NjJ9.SWNUSlo5CYIfwLZD3ZMrGUuC7QGwbCZzkJMHT1DHv4E\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 19:38:48','2026-07-01 11:38:47','2026-07-01 11:38:47',NULL),(10,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI5N2RiZGNmMmU3YWE0ZTQ0YjI5NDI4MDNmYjM2YWMxZSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyOTA2MzUzLCJleHAiOjE3ODI5OTI3NTN9.6JXGgk_3px_MdSbplDOfFZnOzDGNLvU65le5wFJW-Bs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-01 19:47:45','2026-07-01 11:47:44','2026-07-01 11:47:44',NULL),(11,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',NULL,'anonymous','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI3OTJkMDBiMjcyMTM0NTcyYjI4NjFkZGJmZDNhM2Y4YyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwiaWF0IjoxNzgyOTA2NDY3LCJleHAiOjE3ODI5OTI4Njd9.9qsWMA09PJTB5rxQc0eMDGK3MKYSNXvkimqqyxTOlMU\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:11:11','2026-07-03 09:11:11','2026-07-03 09:11:11',NULL),(12,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzNWVjZDM4MmU3YzM0YTM2OTZlMTRmYzg2YTZiMGYzZSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA2OTk3MSwiZXhwIjoxNzgzMTU2MzcxfQ.H8Z-boe5tjL_L4gP17bmqblNWDoVxbTQLvC0Rt1IfJM\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:13:02','2026-07-03 09:13:02','2026-07-03 09:13:02',NULL),(13,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyMTY5NWU0ZmZjOTc0YjhjYTlmODJlYzczZGIyYzI2YyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA2OTk4MywiZXhwIjoxNzgzMTU2MzgzfQ.7KfRnegMf3AP3VTtXrUnDeqjSEVDYjCfoolHNG6cHWs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:17:33','2026-07-03 09:17:32','2026-07-03 09:17:32',NULL),(14,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2ZDkyNWNiNTZkOGU0ZTUyOTIwYjM3MTNlZTMxNmE0YyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MDI1OCwiZXhwIjoxNzgzMTU2NjU4fQ.xBLpKek4WqUtSTKbwnx1RlsNmLlIWNDXAywN0QrVr8k\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:23:38','2026-07-03 09:23:37','2026-07-03 09:23:37',NULL),(15,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJjMjE5MDg5N2Q5N2Q0YjliOGUyY2YxMDM1YjliZDE2OSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MDYxOSwiZXhwIjoxNzgzMTU3MDE5fQ.o_L_4nPp0tMUCK_4wzh97mjFPRd9lpjsfmpzxycEa4I\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:26:41','2026-07-03 09:26:40','2026-07-03 09:26:40',NULL),(16,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJiNzBhMTY5NmNlNTQ0M2RhYjdmM2JjNTRkM2ZlOTI1NiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MDgwMiwiZXhwIjoxNzgzMTU3MjAyfQ.n02zj_Odl7WaaEDefEIvJ2h64DF4TSAlit8gYLMi9dY\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:30:08','2026-07-03 09:30:08','2026-07-03 09:30:08',NULL),(17,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI0MTE4MGQ5ODczMTE0YWJiODE1ZDFjYzg2NzcyNDI0MyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MTAwOSwiZXhwIjoxNzgzMTU3NDA5fQ.y9OuMSqLFdwZVIJg8clRypj_vPmsEFFjmHKGYRSd0Lc\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:34:08','2026-07-03 09:34:07','2026-07-03 09:34:07',NULL),(18,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiI2NGM2OGU3MjU4MWQ0YzVkOTk5ODY1ODUzODhlZTg2OSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MTI1MywiZXhwIjoxNzgzMTU3NjUzfQ.f4aafSmBsauz3smVr9Nmzg-_lQuVZDIbUvNry3-rTpU\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:39:32','2026-07-03 09:39:31','2026-07-03 09:39:31',NULL),(19,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkOGMzMTRiMmJiYjY0NGQ1YTgxYTk1Mjg5MmJjODdkYSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MTU3NywiZXhwIjoxNzgzMTU3OTc3fQ.hMwsEfb5XuXzm5xOzxf6F0MfaWD96rhxzvfRPf-qUyI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:47:51','2026-07-03 09:47:50','2026-07-03 09:47:50',NULL),(22,'用户管理',1,'com.oa.system.service.SysUserServiceImpl.createUser','POST',1,'admin','/system/user','127.0.0.1','{\"id\":null,\"username\":\"yc\",\"password\":\"114514\",\"nickname\":\"kk\",\"email\":null,\"phone\":null,\"deptId\":2,\"status\":0,\"roleIds\":null}',NULL,0,'','2026-07-03 17:50:47','2026-07-03 09:50:46','2026-07-03 09:50:46',NULL),(23,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkNjA3MzBjMTcyZDM0NjBmOGNkNDJhNTBlMmYzZDk2NCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MjA3NCwiZXhwIjoxNzgzMTU4NDc0fQ.gak6RZtEejppu9F2Ldcvs-Ke8tdHrra0sTBf6zJg-hs\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:53:23','2026-07-03 09:53:22','2026-07-03 09:53:22',NULL),(24,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJkNGNlNjRhM2U2ZDY0YzNmOTI4Mjk4OTc4MTg0YzZjZSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MjQwNSwiZXhwIjoxNzgzMTU4ODA1fQ.vafZUC_POuqSQHg4WnokNhxJi145Qoa4Kb4nKxAK3aI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 17:54:11','2026-07-03 09:54:11','2026-07-03 09:54:11',NULL),(25,'用户管理',3,'com.oa.system.service.SysUserServiceImpl.deleteUser','DELETE',1,'admin','/system/user/2','127.0.0.1','2',NULL,0,'','2026-07-03 17:55:05','2026-07-03 09:55:04','2026-07-03 09:55:04',NULL),(27,'用户管理',4,'com.oa.system.service.SysUserServiceImpl.assignRoles','PUT',1,'admin','/system/user/roles','127.0.0.1','{\"userId\":2,\"roleIds\":[3]}',NULL,0,'','2026-07-03 18:21:45','2026-07-03 10:21:44','2026-07-03 10:21:44',NULL),(28,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIzYmJiNzQ0NDY2NjU0OGU5ODY1ZjcxYzY2NjdjMDRiYyIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiJhZG1pbiIsImlhdCI6MTc4MzA3MjQ3NywiZXhwIjoxNzgzMTU4ODc3fQ.zzhdS1DN6LY83aIJqDyjGD5nUkfcQo2bZUXAZJFH3uA\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 18:22:25','2026-07-03 10:22:25','2026-07-03 10:22:25',NULL),(29,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIxZTdiZTJmODNlMTA0YjVlOWJiZWI5YmE2NzBmMzZlZCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwNzQ0ODksImV4cCI6MTc4MzE2MDg4OX0.0wdmcwqCN6QiycHntBplGFQZqDqIn7P55xGiQgeDPlk\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 18:30:11','2026-07-03 10:30:10','2026-07-03 10:30:10',NULL),(30,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIyMTNmZWFlMmZiNWI0MjdhOTY4NGI2MDYxODdkM2JiOSIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwNzQ4NDMsImV4cCI6MTc4MzE2MTI0M30.vXQtlVzK1BuYi3HIPef_lAspQ47TmDRqpmQ77s1IbwM\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 18:51:45','2026-07-03 10:51:45','2026-07-03 10:51:45',NULL),(31,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlZGM2YWM2MzNhMjA0NzA2ODFkZjllMGQ3MDZhZmZkZiIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwNzY0MzUsImV4cCI6MTc4MzE2MjgzNX0.h3gaVqpoxH7CWb1iM6qZ1wGyTAoyHlZTsT1DQOPOjhI\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 21:03:24','2026-07-03 13:03:24','2026-07-03 13:03:24',NULL),(32,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiJlZmU2OWI4NWI4NjU0ZjRmYjQzODE5YTlmZWZlMWJiOCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwODM4MDUsImV4cCI6MTc4MzE3MDIwNX0.bGx3cE0qYvWkm4RL0UC0253ipcC1sJy31NuPUuVceww\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 21:03:34','2026-07-03 13:03:34','2026-07-03 13:03:34',NULL),(33,'认证管理',7,'com.oa.system.controller.AuthController.logout','POST',1,'admin','/auth/logout','127.0.0.1','\"Bearer eyJhbGciOiJIUzI1NiJ9.eyJqdGkiOiIwYjU3ZjZkZDgwM2Y0YzZmYTJmYWJjMGNjZjU3NTFiNCIsInN1YiI6IjEiLCJ1c2VybmFtZSI6ImFkbWluIiwicm9sZXMiOiIiLCJpYXQiOjE3ODMwODM4MTgsImV4cCI6MTc4MzE3MDIxOH0.3wEhQGPvD1Liopc6bKcYQjyMLJUEsdasz6pvuK0m2yM\"','{\"code\":200,\"message\":\"操作成功\",\"data\":null}',0,'','2026-07-03 21:06:09','2026-07-03 13:06:09','2026-07-03 13:06:09',NULL);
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
INSERT INTO `sys_role` VALUES (1,'超级管理员','admin',0,0,'admin','2026-06-30 11:02:18','2026-06-30 11:02:18',0),(2,'部门经理','manager',0,0,'manager','2026-07-03 10:21:31','2026-07-03 10:21:31',1),(3,'普通员工','employee',0,0,'employee','2026-07-03 10:21:31','2026-07-03 10:21:31',2);
/*!40000 ALTER TABLE `sys_role` ENABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user`
--

LOCK TABLES `sys_user` WRITE;
/*!40000 ALTER TABLE `sys_user` DISABLE KEYS */;
INSERT INTO `sys_user` VALUES (1,1,'admin','$2a$12$LpiMkqLCvUUop8Z36iypUuQyP.X7mPAHAUpF3ozDuL6TPki/khfji','系统管理员',NULL,NULL,1,'2026-06-30 11:02:30','2026-06-30 11:02:30',NULL,0,NULL),(2,2,'yc','$2a$10$nij0ncz9Rs/VDH5EI0b0BeSJKiLa7dBVQE8JU0wizpMJ1tpFkoJH6',NULL,NULL,NULL,0,'2026-07-03 17:50:47','2026-07-03 17:50:47','kk',0,NULL);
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
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户角色关联';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user_role`
--

LOCK TABLES `sys_user_role` WRITE;
/*!40000 ALTER TABLE `sys_user_role` DISABLE KEYS */;
INSERT INTO `sys_user_role` VALUES (1,1,1),(12,2,3);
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

-- Dump completed on 2026-07-03 21:18:09
