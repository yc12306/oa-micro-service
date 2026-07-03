package com.oa.system.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("sys_oper_log")
public class SysOperLog {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String title;

    private Integer businessType;

    private String method;

    private String requestMethod;

    private Long operUserId;

    private String operName;

    private Long deptId;

    private String operUrl;

    private String operIp;

    private String operParam;

    private String jsonResult;

    private Integer status;  // 1成功 0失败

    private String errorMsg;

    private LocalDateTime operTime;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}