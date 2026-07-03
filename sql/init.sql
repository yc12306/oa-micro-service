-- OA 系统初始化脚本
-- 数据库: oa_db

USE oa_db;

-- 部门表
CREATE TABLE IF NOT EXISTS sys_dept (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '部门ID',
    parent_id   BIGINT       DEFAULT 0 COMMENT '父部门ID',
    dept_name   VARCHAR(50)  NOT NULL COMMENT '部门名称',
    order_num   INT          DEFAULT 0 COMMENT '显示顺序',
    leader      VARCHAR(50)  DEFAULT NULL COMMENT '负责人',
    phone       VARCHAR(20)  DEFAULT NULL COMMENT '联系电话',
    status      TINYINT      DEFAULT 0 COMMENT '状态(0正常 1停用)',
    del_flag    TINYINT      DEFAULT 0 COMMENT '删除标志(0存在 1删除)',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='部门表';

-- 角色表
CREATE TABLE IF NOT EXISTS sys_role (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '角色ID',
    role_name   VARCHAR(50)  NOT NULL COMMENT '角色名称',
    role_key    VARCHAR(50)  NOT NULL COMMENT '角色标识',
    status      TINYINT      DEFAULT 0 COMMENT '状态(0正常 1停用)',
    del_flag    TINYINT      DEFAULT 0 COMMENT '删除标志(0存在 1删除)',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_role_key (role_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

-- 用户表
CREATE TABLE IF NOT EXISTS sys_user (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    username    VARCHAR(50)  NOT NULL COMMENT '用户名',
    password    VARCHAR(100) NOT NULL COMMENT '密码',
    nickname    VARCHAR(50)  DEFAULT NULL COMMENT '昵称',
    email       VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    phone       VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
    dept_id     BIGINT       DEFAULT NULL COMMENT '部门ID',
    status      TINYINT      DEFAULT 0 COMMENT '状态(0正常 1停用)',
    del_flag    TINYINT      DEFAULT 0 COMMENT '删除标志(0存在 1删除)',
    create_time DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 用户角色关联表
CREATE TABLE IF NOT EXISTS sys_user_role (
    user_id BIGINT NOT NULL COMMENT '用户ID',
    role_id BIGINT NOT NULL COMMENT '角色ID',
    PRIMARY KEY (user_id, role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户角色关联表';

-- 初始化数据
INSERT INTO sys_dept (id, parent_id, dept_name, order_num, leader, status) VALUES
(1, 0, '总公司', 0, '管理员', 0),
(2, 1, '研发部', 1, '张三', 0),
(3, 1, '市场部', 2, '李四', 0),
(4, 2, '后端组', 1, '王五', 0)
ON DUPLICATE KEY UPDATE dept_name = VALUES(dept_name);

INSERT INTO sys_role (id, role_name, role_key, status) VALUES
(1, '超级管理员', 'admin', 0),
(2, '普通用户', 'common', 0)
ON DUPLICATE KEY UPDATE role_name = VALUES(role_name);

-- 密码: 123456 (BCrypt)
INSERT INTO sys_user (id, username, password, nickname, dept_id, status) VALUES
(1, 'admin', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE/sL5qBPQVeO6', '管理员', 1, 0)
ON DUPLICATE KEY UPDATE nickname = VALUES(nickname);

INSERT INTO sys_user_role (user_id, role_id) VALUES (1, 1)
ON DUPLICATE KEY UPDATE role_id = VALUES(role_id);

-- 操作日志表
CREATE TABLE IF NOT EXISTS sys_oper_log (
    id             BIGINT        NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    title          VARCHAR(50)   DEFAULT NULL COMMENT '模块标题',
    business_type  TINYINT       DEFAULT 0 COMMENT '业务类型',
    method         VARCHAR(200)  DEFAULT NULL COMMENT '方法名称',
    request_method VARCHAR(10)   DEFAULT NULL COMMENT '请求方式',
    oper_user_id   BIGINT        DEFAULT NULL COMMENT '操作人ID',
    oper_name      VARCHAR(50)   DEFAULT NULL COMMENT '操作人员',
    dept_id        BIGINT        DEFAULT NULL COMMENT '部门ID',
    oper_url       VARCHAR(255)  DEFAULT NULL COMMENT '请求URL',
    oper_ip        VARCHAR(50)   DEFAULT NULL COMMENT '主机地址',
    oper_param     TEXT          COMMENT '请求参数',
    json_result    TEXT          COMMENT '返回结果',
    status         TINYINT       DEFAULT 0 COMMENT '操作状态(0正常 1异常)',
    error_msg      VARCHAR(500)  DEFAULT NULL COMMENT '错误消息',
    oper_time      DATETIME      DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    PRIMARY KEY (id),
    KEY idx_oper_time (oper_time),
    KEY idx_dept_id (dept_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';
