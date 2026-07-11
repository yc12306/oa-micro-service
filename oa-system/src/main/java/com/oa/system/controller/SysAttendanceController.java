package com.oa.system.controller;

import com.oa.common.result.Result;
import com.oa.system.entity.SysAttendance;
import com.oa.system.service.DataScopeService;
import com.oa.system.service.SysAttendanceService;
import com.oa.system.vo.AttendanceRecordVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 考勤管理控制器
 */
@Tag(name = "考勤管理")
@RestController
@RequestMapping("/attendance")
@RequiredArgsConstructor
public class SysAttendanceController {

    private final SysAttendanceService attendanceService;
    private final DataScopeService dataScopeService;

    @Operation(summary = "上班打卡")
    @PostMapping("/checkIn")
    public Result<Void> checkIn() {
        attendanceService.checkIn();
        return Result.ok();
    }

    @Operation(summary = "下班打卡")
    @PostMapping("/checkOut")
    public Result<Void> checkOut() {
        attendanceService.checkOut();
        return Result.ok();
    }

    @Operation(summary = "获取今日打卡状态")
    @GetMapping("/today")
    public Result<SysAttendance> today() {
        return Result.ok(attendanceService.getTodayStatus());
    }

    @Operation(summary = "获取打卡记录")
    @GetMapping("/record")
    public Result<List<AttendanceRecordVO>> record() {
        // 🔥 根据角色动态返回不同数据
        if (dataScopeService.isAdmin()) {
            // 管理员：查看所有打卡记录
            return Result.ok(attendanceService.getAllRecords());
        } else if (dataScopeService.isManager()) {
            // 部门经理：查看本部门打卡记录
            return Result.ok(attendanceService.getDeptRecords());
        } else {
            // 普通员工：仅查看自己的打卡记录
            return Result.ok(attendanceService.getMyRecords());
        }
    }
}