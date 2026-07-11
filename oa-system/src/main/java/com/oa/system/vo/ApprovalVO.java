// oa-system/src/main/java/com/oa/system/vo/ApprovalVO.java
package com.oa.system.vo;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class ApprovalVO {
    private Long id;
    private String title;
    private String type;
    private String typeName;
    private Long applicantId;
    private String applicantName;    // 申请人姓名
    private String applicantNickname; // 申请人昵称
    private Long deptId;
    private String deptName;          // 部门名称
    private String content;
    private String reason;
    private BigDecimal amount;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private BigDecimal days;
    private Integer status;
    private String statusText;
    private Long approverId;
    private String approverName;      // 审批人姓名
    private String approverNickname;  // 审批人昵称
    private LocalDateTime approveTime;
    private String approveRemark;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
