package com.oa.system.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("sys_user")
public class SysUser {

    @TableId(type = IdType.AUTO)
    private Long id;

    private String username;

    private String password;

    private String nickname;

    private String email;

    private String phone;

    private Long deptId;

    private String avatar;

    private Integer status;  // 1启用 0停用

    private Integer delFlag; // 0未删除 1已删除

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}