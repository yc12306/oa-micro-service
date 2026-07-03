import request, { Result } from './request'

export interface RoleVO {
  id?: number
  roleName: string
  roleKey: string
  status?: number
}

export function listRoles() {
  return request.get<any, Result<RoleVO[]>>('/system/role/list')
}

export function getRole(id: number) {
  return request.get<any, Result<RoleVO>>(`/system/role/${id}`)
}

export function createRole(data: RoleVO) {
  return request.post<any, Result<void>>('/system/role', data)
}

export function updateRole(data: RoleVO) {
  return request.put<any, Result<void>>('/system/role', data)
}

export function deleteRole(id: number) {
  return request.delete<any, Result<void>>(`/system/role/${id}`)
}
