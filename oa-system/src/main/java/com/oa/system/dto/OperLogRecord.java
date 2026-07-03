package com.oa.system.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class OperLogRecord {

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

    private Integer status;

    private String errorMsg;

    private LocalDateTime operTime;
}