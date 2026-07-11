import request, { Result } from './request'

export interface PasswordUpdateRequest {
    oldPassword: string
    newPassword: string
}

export function getProfile() {
    return request.get<Result<any>>('/system/profile')
}

export function updateProfile(data: any) {
    return request.put<Result<void>>('/system/profile', data)
}

export function updatePassword(data: PasswordUpdateRequest) {
    return request.put<Result<void>>('/system/profile/password', data)
}