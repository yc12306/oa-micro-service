package com.oa.system.dto;

import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class ApprovalSubmitDTO {
    private String title;
    private String type; // leave / expense
    private String content;
    private String reason;
    private BigDecimal amount;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private BigDecimal days;
}
