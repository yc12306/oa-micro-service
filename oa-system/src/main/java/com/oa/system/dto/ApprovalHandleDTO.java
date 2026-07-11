package com.oa.system.dto;

import lombok.Data;

@Data
public class ApprovalHandleDTO {
    private Long id;
    private Integer status; // 1通过 / 2驳回
    private String approveRemark;
}
