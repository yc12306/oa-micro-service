// oa-web/src/stores/user.ts
import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { getMenuTree, getPermissions, type MenuVO } from '@/api/menu'

export const useUserStore = defineStore('user', () => {
    // ========== 状态 ==========
    const token = ref(localStorage.getItem('token') || '')
    const userId = ref(Number(localStorage.getItem('userId') || 0))
    const username = ref(localStorage.getItem('username') || '')
    const nickname = ref(localStorage.getItem('nickname') || '')
    const deptId = ref(Number(localStorage.getItem('deptId') || 0))
    const roles = ref<string[]>(JSON.parse(localStorage.getItem('roles') || '[]'))
    const permissions = ref<Set<string>>(new Set(JSON.parse(localStorage.getItem('permissions') || '[]')))
    const menus = ref<MenuVO[]>([])
    const dynamicRoutesAdded = ref(false)

    // ========== 计算属性 ==========
    const isAdmin = computed(() => roles.value.includes('admin'))

    // ========== 工具函数：构建菜单树（仅当后端返回扁平数据时使用） ==========
    function buildMenuTree(flatMenus: any[]): MenuVO[] {
        if (!Array.isArray(flatMenus) || flatMenus.length === 0) {
            return []
        }

        const menuMap = new Map<number, any[]>()
        flatMenus.forEach(menu => {
            const parentId = menu.parentId || 0
            if (!menuMap.has(parentId)) {
                menuMap.set(parentId, [])
            }
            menuMap.get(parentId)!.push({ ...menu, children: [] })
        })

        function buildTree(parentId: number): any[] {
            const children = menuMap.get(parentId) || []
            return children.map(child => ({
                ...child,
                children: buildTree(child.id)
            }))
        }

        return buildTree(0)
    }

    // ========== 方法 ==========
    function setUserInfo(data: {
        token: string
        userId: number
        username: string
        nickname?: string
        deptId?: number
        roles: string[]
    }) {
        token.value = data.token
        userId.value = data.userId
        username.value = data.username
        nickname.value = data.nickname || data.username
        deptId.value = data.deptId || 0
        roles.value = data.roles || []

        localStorage.setItem('token', data.token)
        localStorage.setItem('userId', String(data.userId))
        localStorage.setItem('username', data.username)
        localStorage.setItem('nickname', data.nickname || data.username)
        localStorage.setItem('deptId', String(data.deptId || 0))
        localStorage.setItem('roles', JSON.stringify(roles.value))
    }

    async function fetchPermissionsAndMenus() {
        try {
            console.log('🔄 开始获取菜单和权限...')

            const [menuRes, permRes] = await Promise.all([
                getMenuTree(),
                getPermissions()
            ])

            console.log('📦 menuRes 原始数据:', menuRes)
            console.log('📦 permRes 原始数据:', permRes)

            // 提取数据
            let menuData: MenuVO[] = []
            let permData: string[] = []

            // 🔥 处理菜单数据 - 后端已经返回树形结构
            if (menuRes && typeof menuRes === 'object' && 'data' in menuRes) {
                const data = menuRes.data
                if (Array.isArray(data)) {
                    // 检查是否是树形结构（有 children）
                    if (data.length > 0 && 'children' in data[0]) {
                        // ✅ 已经是树形结构，直接使用
                        menuData = data
                        console.log('📋 后端返回的是树形结构，直接使用')
                    } else {
                        // 扁平结构，需要构建树
                        menuData = buildMenuTree(data)
                        console.log('📋 后端返回的是扁平结构，需要构建树')
                    }
                }
            }

            // 处理权限数据
            if (permRes && typeof permRes === 'object' && 'data' in permRes) {
                permData = Array.isArray(permRes.data) ? permRes.data : []
            }

            console.log('📋 菜单数据:', menuData)
            console.log('📋 顶级菜单数量:', menuData.length)

            // 打印子菜单信息
            menuData.forEach(menu => {
                console.log(`  📁 ${menu.menuName} (子菜单数: ${menu.children?.length || 0})`)
                if (menu.children && menu.children.length > 0) {
                    menu.children.forEach(child => {
                        console.log(`      📄 ${child.menuName}`)
                    })
                }
            })

            // 保存到 store
            menus.value = menuData
            permissions.value = new Set(permData)

            localStorage.setItem('permissions', JSON.stringify(Array.from(permissions.value)))

            console.log('✅ 菜单已保存，数量:', menus.value.length)
            return menus.value
        } catch (error) {
            console.error('❌ 获取菜单和权限失败:', error)
            menus.value = []
            permissions.value = new Set()
            return []
        }
    }

    function logout() {
        token.value = ''
        userId.value = 0
        username.value = ''
        nickname.value = ''
        deptId.value = 0
        roles.value = []
        permissions.value = new Set()
        menus.value = []
        dynamicRoutesAdded.value = false
        localStorage.clear()
    }

    return {
        token,
        userId,
        username,
        nickname,
        deptId,
        roles,
        permissions,
        menus,
        dynamicRoutesAdded,
        isAdmin,
        setUserInfo,
        fetchPermissionsAndMenus,
        logout
    }
})