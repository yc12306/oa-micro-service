package com.oa.system.service;

import com.oa.system.entity.SysAttendance;
import com.oa.system.vo.AttendanceRecordVO;

import java.util.List;

/**
 * 考勤管理服务接口
 */
public interface SysAttendanceService {

    /**
     * 上班打卡
     */
    void checkIn();

    /**
     * 下班打卡
     */
    void checkOut();

    /**
     * 获取今日打卡状态
     */
    SysAttendance getTodayStatus();

    /**
     * 获取我的打卡记录（普通员工）
     */
    List<AttendanceRecordVO> getMyRecords();

    /**
     * 获取本部门打卡记录（部门经理）
     */
    List<AttendanceRecordVO> getDeptRecords();

    /**
     * 获取所有打卡记录（管理员）
     */
    List<AttendanceRecordVO> getAllRecords();
}