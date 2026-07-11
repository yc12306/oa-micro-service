// oa-web/src/api/attendance.ts
import request from './request'

/**
 * 上班打卡
 */
export const checkIn = () => {
    return request({
        url: '/attendance/checkIn',
        method: 'post'
    })
}

/**
 * 下班打卡
 */
export const checkOut = () => {
    return request({
        url: '/attendance/checkOut',
        method: 'post'
    })
}

/**
 * 获取今日打卡状态
 */
export const getTodayStatus = () => {
    return request({
        url: '/attendance/today',
        method: 'get'
    })
}

/**
 * 获取打卡记录列表
 * 根据当前用户角色自动返回不同数据：
 * - 管理员：所有用户的打卡记录
 * - 部门经理：本部门的打卡记录
 * - 普通员工：自己的打卡记录
 */
export const getAttendanceRecord = () => {
    return request({
        url: '/attendance/record',
        method: 'get'
    })
}