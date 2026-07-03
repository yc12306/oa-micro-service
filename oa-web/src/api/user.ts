import request, { Result } from './request'

export interface UserVO {
  id?: number
  username: string
  nickname?: string
  email?: string
  phone?: string
  deptId?: number
  deptName?: string
  status?: number
  roleIds?: number[]
  roleNames?: string[]
  password?: string
}

export function listUsers(params?: { username?: string; deptId?: number }) {
  return request.get<any, Result<UserVO[]>>('/system/user/list', { params })
}

export function getUser(id: number) {
  return request.get<any, Result<UserVO>>(`/system/user/${id}`)
}

export function createUser(data: UserVO) {
  return request.post<any, Result<void>>('/system/user', data)
}

export function updateUser(data: UserVO) {
  return request.put<any, Result<void>>('/system/user', data)
}

export function deleteUser(id: number) {
  return request.delete<any, Result<void>>(`/system/user/${id}`)
}

export function assignRoles(data: { userId: number; roleIds: number[] }) {
  return request.put<any, Result<void>>('/system/user/roles', data)
}
