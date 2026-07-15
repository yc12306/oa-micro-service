import request from './request'
import type { Result } from './request'

// ========== 类型定义 ==========

/**
 * 密码修改请求参数
 */
export interface PasswordUpdateRequest {
    oldPassword: string
    newPassword: string
}

/**
 * 个人信息更新请求参数
 */
export interface ProfileUpdateRequest {
    nickname?: string
    email?: string
    phone?: string
}

/**
 * 个人信息响应数据
 */
export interface ProfileInfo {
    id: number
    username: string
    nickname: string
    email: string
    phone: string
    deptId: number
    deptName: string
    avatar: string
    roleNames: string[]
    status: number
    createTime: string
    updateTime: string
}

// ========== API 方法 ==========

/**
 * 获取个人信息
 * @returns Promise<ProfileInfo>
 */
export function getProfile() {
    return request.get<ProfileInfo>('/system/profile')
}

/**
 * 更新个人信息
 * @param data - 个人信息更新参数
 * @returns Promise<void>
 */
export function updateProfile(data: ProfileUpdateRequest) {
    return request.put<void>('/system/profile', data)
}

/**
 * 修改密码
 * @param data - 密码修改参数 { oldPassword, newPassword }
 * @returns Promise<void>
 */
export function updatePassword(data: PasswordUpdateRequest) {
    return request.put<void>('/system/profile/password', data)
}

/**
 * 上传头像
 * @param file - 头像文件
 * @returns Promise<string> - 头像 URL
 */
export function uploadAvatar(file: File) {
    const formData = new FormData()
    formData.append('file', file)
    return request.post<string>('/system/profile/avatar', formData, {
        headers: {
            'Content-Type': 'multipart/form-data'
        }
    })
}