import request, { Result } from './request'

export interface DeptTreeVO {
  id: number
  parentId: number
  deptName: string
  orderNum?: number
  leader?: string
  phone?: string
  status?: number
  children?: DeptTreeVO[]
}

export function getDeptTree() {
  return request.get<any, Result<DeptTreeVO[]>>('/system/dept/tree')
}

export function getDept(id: number) {
  return request.get<any, Result<DeptTreeVO>>(`/system/dept/${id}`)
}

export function createDept(data: Partial<DeptTreeVO>) {
  return request.post<any, Result<void>>('/system/dept', data)
}

export function updateDept(data: Partial<DeptTreeVO>) {
  return request.put<any, Result<void>>('/system/dept', data)
}

export function deleteDept(id: number) {
  return request.delete<any, Result<void>>(`/system/dept/${id}`)
}
