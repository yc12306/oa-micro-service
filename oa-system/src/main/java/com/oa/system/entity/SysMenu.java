package com.oa.system.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("sys_menu")
public class SysMenu {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long parentId;

    private String menuName;

    private Integer menuType; // 1目录 2菜单 3按钮

    private String path;

    private String component;

    private String permission;

    private String icon;

    private Integer orderNum;

    private Integer status;  // 1启用 0停用

    private Integer delFlag; // 0未删除 1已删除

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}