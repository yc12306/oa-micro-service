package com.oa.system.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.oa.common.context.UserContext;
import com.oa.common.context.UserContextHolder;
import com.oa.system.entity.*;
import com.oa.system.mapper.*;
import com.oa.system.vo.DashboardVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class DashboardServiceImpl implements DashboardService {
    private final SysUserMapper userMapper;
    private final SysApprovalMapper approvalMapper;
    private final SysNoticeMapper noticeMapper;
    private final SysAttendanceMapper attendanceMapper;
    private final DataScopeService dataScopeService;

    @Override
    public DashboardVO getStatistics() {
        DashboardVO vo = new DashboardVO();

        // 🔥 修复：使用 UserContext，不是 LoginUser
        UserContext context = UserContextHolder.require();
        Long userId = context.getUserId();
        Long deptId = context.getDeptId();
        boolean isAdmin = dataScopeService.isAdmin();

        // 1. 用户总数
        if (isAdmin) {
            vo.setUserTotal(userMapper.selectCount(new LambdaQueryWrapper<>()));
        } else if (deptId != null) {
            vo.setUserTotal(userMapper.selectCount(new LambdaQueryWrapper<SysUser>().eq(SysUser::getDeptId, deptId)));
        } else {
            vo.setUserTotal(1L);
        }

        // 2. 待审批
        LambdaQueryWrapper<SysApproval> approvalWrapper = new LambdaQueryWrapper<SysApproval>()
                .eq(SysApproval::getStatus, 0);
        if (!isAdmin) {
            if (deptId != null) {
                approvalWrapper.eq(SysApproval::getDeptId, deptId);
            } else {
                approvalWrapper.eq(SysApproval::getApplicantId, userId);
            }
        }
        vo.setPendingApproval(approvalMapper.selectCount(approvalWrapper));

        // 3. 今日公告
        LambdaQueryWrapper<SysNotice> noticeWrapper = new LambdaQueryWrapper<SysNotice>()
                .eq(SysNotice::getStatus, 1)
                .apply("DATE(publish_time) = CURDATE()");
        vo.setTodayNotice(noticeMapper.selectCount(noticeWrapper));

        // 4. 今日考勤
        LambdaQueryWrapper<SysAttendance> attWrapper = new LambdaQueryWrapper<SysAttendance>()
                .apply("DATE(check_date) = CURDATE()")
                .ne(SysAttendance::getStatus, 0);
        vo.setTodayAttendance(attendanceMapper.selectCount(attWrapper));

        return vo;
    }
}