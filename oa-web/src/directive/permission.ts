import { Directive } from 'vue'
import { useUserStore } from '@/stores/user'

export const permission: Directive = {
    mounted(el, binding) {
        const userStore = useUserStore()
        const requiredPermissions = binding.value as string[]

        if (!requiredPermissions || requiredPermissions.length === 0) {
            return
        }

        const hasPermission = requiredPermissions.some(p => userStore.permissions.has(p))
        if (!hasPermission) {
            el.parentNode?.removeChild(el)
        }
    }
}