package com.oa.system.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@TableName("sys_approval")
public class SysApproval {
    @TableId(type = IdType.AUTO)
    private Long id;
    private String title;
    private String type;
    private Long applicantId;
    private Long deptId;
    private String content;
    private String reason;
    private BigDecimal amount;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private BigDecimal days;
    private Integer status;
    private Long approverId;
    private LocalDateTime approveTime;
    private String approveRemark;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
    @TableLogic
    private Integer delFlag;
}
