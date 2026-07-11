// oa-web/src/api/notice.ts
import request from './request'

/**
 * 公告数据类型
 */
export interface Notice {
    id: number
    title: string
    content: string
    type: string          // notice-通知, announcement-公告
    status: number        // 0-草稿, 1-已发布
    publishTime: string
    createBy: number
    createTime: string
    updateTime: string
    delFlag: number
}

/**
 * 公告查询参数
 */
export interface NoticeQueryParams {
    current?: number
    size?: number
    title?: string
    type?: string
}

/**
 * 发布公告（管理员）
 */
export const createNotice = (data: {
    title: string
    content: string
    type: string
    status?: number
}) => {
    return request({
        url: '/notice',
        method: 'post',
        data
    })
}

/**
 * 更新公告（管理员）
 */
export const updateNotice = (data: {
    id: number
    title?: string
    content?: string
    type?: string
    status?: number
}) => {
    return request({
        url: '/notice',
        method: 'put',
        data
    })
}

/**
 * 删除公告（管理员）
 */
export const deleteNotice = (id: number) => {
    return request({
        url: `/notice/${id}`,
        method: 'delete'
    })
}

/**
 * 获取公告详情
 */
export const getNoticeDetail = (id: number) => {
    return request({
        url: `/notice/${id}`,
        method: 'get'
    })
}

/**
 * 分页查询公告列表
 */
export const getNoticeList = (params: NoticeQueryParams) => {
    return request({
        url: '/notice/list',
        method: 'get',
        params
    })
}

/**
 * 获取最新公告列表（工作台使用）
 */
export const getLatestNotices = (limit: number = 3) => {
    return request({
        url: '/notice/latest',
        method: 'get',
        params: { limit }
    })
}

/**
 * 发布公告（草稿→发布）（管理员）
 */
export const publishNotice = (id: number) => {
    return request({
        url: `/notice/${id}/publish`,
        method: 'post'
    })
}

/**
 * 撤回公告（发布→草稿）（管理员）
 */
export const unpublishNotice = (id: number) => {
    return request({
        url: `/notice/${id}/unpublish`,
        method: 'post'
    })
}