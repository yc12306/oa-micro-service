import request from './request'

export const submitApproval = (data: any) => request({ url: '/approval/submit', method: 'post', data })
export const handleApproval = (data: any) => request({ url: '/approval/handle', method: 'post', data })
export const revokeApproval = (id: number) => request({ url: `/approval/${id}`, method: 'delete' })
export const getApprovalList = (params: any) => request({ url: '/approval/list', method: 'get', params })
