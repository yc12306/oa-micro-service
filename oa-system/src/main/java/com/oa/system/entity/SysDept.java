package com.oa.system.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("sys_dept")
public class SysDept {

    @TableId(type = IdType.AUTO)
    private Long id;

    private Long parentId;

    private String deptName;

    private Integer orderNum;

    private String leader;

    private String phone;

    private Integer status;  // 0启用 1停用（与代码查询条件匹配）

    private Integer delFlag; // 0未删除 1已删除

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}