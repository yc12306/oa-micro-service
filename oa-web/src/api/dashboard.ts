// oa-web/src/api/dashboard.ts
import request from './request'

/**
 * 获取工作台统计数据
 * 返回：
 * - userTotal: 用户总数
 * - pendingApproval: 待审批数量
 * - todayNotice: 今日公告数量
 * - todayAttendance: 今日考勤人数
 */
export const getDashboardStats = () => {
    return request({
        url: '/dashboard/statistics',
        method: 'get'
    })
}

/**
 * 获取待审批列表（最近3条）
 */
export const getApprovals = () => {
    return request({
        url: '/approval/list',
        method: 'get',
        params: {
            current: 1,
            size: 3
        }
    })
}

/**
 * 获取最新公告（最近3条）
 */
export const getNotices = () => {
    return request({
        url: '/notice/latest',
        method: 'get',
        params: {
            size: 3
        }
    })
}

/**
 * 获取今日考勤状态
 */
export const getAttendanceStatus = () => {
    return request({
        url: '/attendance/today',
        method: 'get'
    })
}