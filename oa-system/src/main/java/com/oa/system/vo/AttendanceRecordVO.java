package com.oa.system.vo;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 打卡记录视图对象（含用户信息）
 */
@Data
public class AttendanceRecordVO {
    private Long id;
    private Long userId;
    private String username;      // 打卡人用户名
    private String nickname;      // 打卡人昵称
    private String deptName;      // 部门名称
    private LocalDate checkDate;
    private LocalDateTime checkInTime;
    private LocalDateTime checkOutTime;
    private Integer status;
    private String statusText;    // 状态文本
    private Integer lateMinutes;
    private BigDecimal workHours;
}