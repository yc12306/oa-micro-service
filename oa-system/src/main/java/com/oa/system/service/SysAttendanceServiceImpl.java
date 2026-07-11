package com.oa.system.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.oa.common.context.UserContextHolder;
import com.oa.common.exception.BusinessException;
import com.oa.system.entity.SysAttendance;
import com.oa.system.entity.SysDept;
import com.oa.system.entity.SysUser;
import com.oa.system.mapper.SysAttendanceMapper;
import com.oa.system.mapper.SysDeptMapper;
import com.oa.system.mapper.SysUserMapper;
import com.oa.system.service.DataScopeService;
import com.oa.system.service.SysAttendanceService;
import com.oa.system.vo.AttendanceRecordVO;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 考勤管理服务实现类
 */
@Service
@RequiredArgsConstructor
public class SysAttendanceServiceImpl implements SysAttendanceService {

    private final SysAttendanceMapper attendanceMapper;
    private final SysUserMapper userMapper;
    private final SysDeptMapper deptMapper;
    private final DataScopeService dataScopeService;

    // ========== 打卡核心方法 ==========

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void checkIn() {
        Long userId = UserContextHolder.require().getUserId();
        LocalDate today = LocalDate.now();
        LocalDateTime now = LocalDateTime.now();

        SysAttendance record = attendanceMapper.selectOne(
                new LambdaQueryWrapper<SysAttendance>()
                        .eq(SysAttendance::getUserId, userId)
                        .eq(SysAttendance::getCheckDate, today)
        );

        if (record != null && record.getCheckInTime() != null) {
            throw new BusinessException("今日已打过上班卡");
        }

        if (record == null) {
            record = new SysAttendance();
            record.setUserId(userId);
            record.setCheckDate(today);
        }

        record.setCheckInTime(now);
        LocalDateTime checkInLimit = today.atTime(9, 0);
        LocalDateTime lateLimit = today.atTime(9, 30);

        if (now.isBefore(checkInLimit)) {
            record.setStatus(1); // 正常
            record.setLateMinutes(0);
        } else if (now.isBefore(lateLimit)) {
            record.setStatus(2); // 迟到
            record.setLateMinutes((int) Duration.between(checkInLimit, now).toMinutes());
        } else {
            record.setStatus(4); // 缺勤
        }

        if (record.getId() == null) {
            attendanceMapper.insert(record);
        } else {
            attendanceMapper.updateById(record);
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void checkOut() {
        Long userId = UserContextHolder.require().getUserId();
        LocalDate today = LocalDate.now();
        LocalDateTime now = LocalDateTime.now();

        SysAttendance record = attendanceMapper.selectOne(
                new LambdaQueryWrapper<SysAttendance>()
                        .eq(SysAttendance::getUserId, userId)
                        .eq(SysAttendance::getCheckDate, today)
        );

        if (record == null || record.getCheckInTime() == null) {
            throw new BusinessException("请先打上班卡");
        }
        if (record.getCheckOutTime() != null) {
            throw new BusinessException("今日已打过下班卡");
        }

        record.setCheckOutTime(now);
        LocalDateTime checkOutLimit = today.atTime(17, 30);

        if (record.getStatus() != 4) { // 如果上班不是缺勤
            if (now.isBefore(checkOutLimit)) {
                record.setStatus(3); // 早退
            } else {
                record.setStatus(1); // 正常
            }
        }

        long minutes = Duration.between(record.getCheckInTime(), now).toMinutes();
        record.setWorkHours(BigDecimal.valueOf(minutes / 60.0).setScale(1, RoundingMode.HALF_UP));

        attendanceMapper.updateById(record);
    }

    @Override
    public SysAttendance getTodayStatus() {
        return attendanceMapper.selectOne(
                new LambdaQueryWrapper<SysAttendance>()
                        .eq(SysAttendance::getUserId, UserContextHolder.require().getUserId())
                        .eq(SysAttendance::getCheckDate, LocalDate.now())
        );
    }

    // ========== 数据权限查询方法（返回带用户信息的VO） ==========

    @Override
    public List<AttendanceRecordVO> getMyRecords() {
        List<SysAttendance> records = attendanceMapper.selectList(
                new LambdaQueryWrapper<SysAttendance>()
                        .eq(SysAttendance::getUserId, UserContextHolder.require().getUserId())
                        .orderByDesc(SysAttendance::getCheckDate)
        );
        return convertToVO(records);
    }

    @Override
    public List<AttendanceRecordVO> getDeptRecords() {
        if (dataScopeService.isAdmin()) {
            return getAllRecords();
        }

        Long deptId = dataScopeService.requireDeptId();
        List<SysAttendance> records = attendanceMapper.selectList(
                new LambdaQueryWrapper<SysAttendance>()
                        .inSql(SysAttendance::getUserId,
                                "SELECT id FROM sys_user WHERE dept_id = " + deptId)
                        .orderByDesc(SysAttendance::getCheckDate)
        );
        return convertToVO(records);
    }

    @Override
    public List<AttendanceRecordVO> getAllRecords() {
        List<SysAttendance> records = attendanceMapper.selectList(
                new LambdaQueryWrapper<SysAttendance>()
                        .orderByDesc(SysAttendance::getCheckDate)
        );
        return convertToVO(records);
    }

    // ========== 转换方法 ==========

    /**
     * 将 SysAttendance 列表转换为 AttendanceRecordVO 列表
     */
    private List<AttendanceRecordVO> convertToVO(List<SysAttendance> records) {
        if (records == null || records.isEmpty()) {
            return new ArrayList<>();
        }

        // 1. 提取所有用户ID
        List<Long> userIds = records.stream()
                .map(SysAttendance::getUserId)
                .distinct()
                .collect(Collectors.toList());

        // 2. 批量查询用户信息
        Map<Long, SysUser> userMap = new HashMap<>();
        if (!userIds.isEmpty()) {
            userMap = userMapper.selectBatchIds(userIds).stream()
                    .collect(Collectors.toMap(SysUser::getId, user -> user));
        }

        // 3. 提取部门ID并查询部门信息
        Set<Long> deptIds = userMap.values().stream()
                .map(SysUser::getDeptId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());

        Map<Long, SysDept> deptMap = new HashMap<>();
        if (!deptIds.isEmpty()) {
            deptMap = deptMapper.selectBatchIds(deptIds).stream()
                    .collect(Collectors.toMap(SysDept::getId, dept -> dept));
        }

        // 4. 转换为VO
        List<AttendanceRecordVO> result = new ArrayList<>();
        for (SysAttendance record : records) {
            AttendanceRecordVO vo = new AttendanceRecordVO();
            BeanUtils.copyProperties(record, vo);

            // 填充用户信息
            SysUser user = userMap.get(record.getUserId());
            if (user != null) {
                vo.setUsername(user.getUsername());
                vo.setNickname(user.getNickname());
                // 填充部门名称
                if (user.getDeptId() != null) {
                    SysDept dept = deptMap.get(user.getDeptId());
                    if (dept != null) {
                        vo.setDeptName(dept.getDeptName());
                    }
                }
            } else {
                vo.setUsername("未知用户");
                vo.setNickname("未知用户");
            }

            // 设置状态文本
            vo.setStatusText(getStatusText(record.getStatus()));

            result.add(vo);
        }

        return result;
    }

    /**
     * 获取状态文本
     */
    private String getStatusText(Integer status) {
        if (status == null) return "未知";
        switch (status) {
            case 0: return "未打卡";
            case 1: return "正常";
            case 2: return "迟到";
            case 3: return "早退";
            case 4: return "缺勤";
            default: return "未知";
        }
    }
}