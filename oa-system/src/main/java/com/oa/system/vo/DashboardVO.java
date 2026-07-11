package com.oa.system.vo;

import lombok.Data;

/**
 * 工作台统计数据的视图对象
 */
@Data
public class DashboardVO {

    /**
     * 用户总数
     * - 管理员：所有用户
     * - 部门经理：本部门用户数
     * - 普通员工：1（仅自己）
     */
    private Long userTotal;

    /**
     * 待审批数量
     * - 管理员：所有待审批
     * - 部门经理：本部门待审批
     * - 普通员工：自己的待审批
     */
    private Long pendingApproval;

    /**
     * 今日公告数量
     * - 所有角色：今日发布的公告数量
     */
    private Long todayNotice;

    /**
     * 今日考勤人数
     * - 管理员：今日已打卡总人数
     * - 部门经理：本部门今日已打卡人数
     * - 普通员工：自己是否已打卡（0或1）
     */
    private Long todayAttendance;
}