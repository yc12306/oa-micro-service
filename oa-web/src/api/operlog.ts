import request, { Result } from './request'

export interface OperLogVO {
  id: number
  title: string
  businessType: number
  requestMethod: string
  operUserId: number
  operName: string
  deptId: number
  operUrl: string
  operIp: string
  status: number
  operTime: string
}

export function listOperLogs(params?: { operName?: string; title?: string }) {
  return request.get<any, Result<OperLogVO[]>>('/system/operlog/list', { params })
}
