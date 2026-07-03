package com.oa.system.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class DeptSaveRequest {

    private Long id;

    @NotBlank(message = "部门名称不能为空")
    private String deptName;

    @NotNull(message = "父级部门不能为空")
    private Long parentId;

    private Integer orderNum;

    private String leader;

    private String phone;

    private Integer status;
}