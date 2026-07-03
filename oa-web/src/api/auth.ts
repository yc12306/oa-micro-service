import request, { Result } from './request'

export interface LoginForm {
  username: string
  password: string
}

export interface LoginResult {
  token: string
  userId: number
  username: string
  nickname: string
  deptId: number
  roles: string[]
  expireSeconds: number
}

export function login(data: LoginForm) {
  return request.post<any, Result<LoginResult>>('/auth/login', data)
}

export function logout() {
  return request.post<any, Result<void>>('/auth/logout')
}
