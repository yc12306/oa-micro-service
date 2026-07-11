import request, { Result } from './request'

export interface MenuVO {
    id: number
    parentId: number
    menuName: string
    menuType: number
    path: string
    component: string
    permission: string
    icon: string
    orderNum: number
    status: number
    children?: MenuVO[]
}

export function getMenuTree() {
    return request.get<Result<MenuVO[]>>('/system/menu/tree')
}

export function getPermissions() {
    return request.get<Result<string[]>>('/system/menu/permissions')
}