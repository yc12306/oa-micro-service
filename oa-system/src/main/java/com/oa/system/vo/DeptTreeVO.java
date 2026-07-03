package com.oa.system.vo;

import lombok.Data;

import java.util.ArrayList;
import java.util.List;

@Data
public class DeptTreeVO {

    private Long id;
    private Long parentId;
    private String deptName;
    private Integer orderNum;
    private String leader;
    private String phone;
    private Integer status;
    private List<DeptTreeVO> children = new ArrayList<>();
}
