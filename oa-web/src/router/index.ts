import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import { useUserStore } from '@/stores/user'
import Layout from '@/views/layout/index.vue'

// ========== 静态路由 ==========
const constantRoutes: RouteRecordRaw[] = [
  { path: '/login', component: () => import('@/views/login/index.vue') },
  { path: '/403', component: () => import('@/views/error/403.vue') },
  { path: '/', redirect: '/dashboard' },
  {
    path: '/dashboard',
    component: Layout,
    children: [
      { path: '', component: () => import('@/views/dashboard/index.vue'), meta: { title: '工作台' } }
    ]
  },
  // ========== 🔥 公告管理静态路由（防止动态路由失败） ==========
  {
    path: '/notice',
    component: Layout,
    meta: { title: '公告管理', icon: 'Bell' },
    children: [
      {
        path: '',
        component: () => import('@/views/notice/index.vue'),
        meta: { title: '公告管理' }
      },
      {
        path: 'detail/:id',
        component: () => import('@/views/notice/detail.vue'),
        meta: { title: '公告详情', hidden: true }
      },
      {
        path: 'editor',
        component: () => import('@/views/notice/editor.vue'),
        meta: { title: '发布公告', hidden: true }
      }
    ]
  },
  // ========== 🔥 审批管理详情路由 ==========
  {
    path: '/approval',
    component: Layout,
    meta: { title: '审批管理', icon: 'DocumentChecked' },
    children: [
      {
        path: '',
        component: () => import('@/views/approval/index.vue'),
        meta: { title: '审批管理' }
      },
      {
        path: 'detail/:id',
        component: () => import('@/views/approval/detail.vue'),
        meta: { title: '审批详情', hidden: true }
      }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes: constantRoutes
})

// 动态导入所有视图组件
const dynamicRouteModules: Record<string, any> = import.meta.glob('../views/**/*.vue')
console.log('📂 可用组件路径:', Object.keys(dynamicRouteModules))

// ========== 路由守卫 ==========
router.beforeEach(async (to, _from, next) => {
  const userStore = useUserStore()
  const token = localStorage.getItem('token')

  if (token) {
    if (to.path === '/login') {
      next('/dashboard')
      return
    }

    if (!userStore.dynamicRoutesAdded) {
      try {
        const menus = await userStore.fetchPermissionsAndMenus()
        console.log('📋 获取到的菜单:', menus)

        if (!menus || menus.length === 0) {
          console.warn('⚠️ 菜单为空，请检查数据库 sys_menu 表')
          userStore.dynamicRoutesAdded = true
          next()
          return
        }

        menus.forEach((menu: any) => {
          // 1. 处理目录 (menuType === 1)
          if (menu.menuType === 1) {
            // 🔥 如果没有子菜单，但有 component，当作功能菜单处理
            if (!menu.children || menu.children.length === 0) {
              if (menu.component) {
                const normalizedComp = menu.component.replace(/\.vue$/, '')
                const componentPath = `../views${normalizedComp.startsWith('/') ? '' : '/'}${normalizedComp}.vue`
                const component = dynamicRouteModules[componentPath]

                if (component) {
                  router.addRoute({
                    path: menu.path,
                    component: Layout,
                    children: [{
                      path: '',
                      component: component,
                      meta: {
                        title: menu.menuName,
                        icon: menu.icon,
                        permission: menu.permission
                      }
                    }]
                  })
                  console.log(`✅ 成功添加顶级菜单路由: ${menu.path} -> ${menu.menuName}`)
                } else {
                  console.warn(`❌ 顶级菜单组件未找到: ${componentPath}`)
                }
              }
              return
            }

            // 原有处理有子菜单的逻辑
            const childRoutes: RouteRecordRaw[] = []

            menu.children.forEach((child: any) => {
              if (child.menuType === 2 && child.component) {
                // 兼容 component 字段是否带 .vue 后缀
                const normalizedComp = child.component.replace(/\.vue$/, '')
                const componentPath = `../views${normalizedComp.startsWith('/') ? '' : '/'}${normalizedComp}.vue`

                console.log(`🔍 尝试加载子组件: ${componentPath}`)
                const component = dynamicRouteModules[componentPath]

                if (component) {
                  // 🔥 修复：只取路径最后一段作为 children 的 path
                  // 例如 /system/user -> user, /system/role -> role
                  const pathParts = child.path.split('/')
                  const childPath = pathParts[pathParts.length - 1] || child.path

                  childRoutes.push({
                    path: childPath,
                    component: component,
                    meta: {
                      title: child.menuName,
                      icon: child.icon,
                      permission: child.permission
                    }
                  })
                  console.log(`✅ 成功添加子路由: ${child.path} -> ${child.menuName}`)
                } else {
                  console.warn(`❌ 子组件未找到: ${componentPath}`)
                  console.log('可用路径:', Object.keys(dynamicRouteModules).filter(p => p.includes('system')))
                }
              }
            })

            if (childRoutes.length > 0) {
              router.addRoute({
                path: menu.path,
                component: Layout,
                meta: { title: menu.menuName, icon: menu.icon },
                children: childRoutes
              })
              console.log(`✅ 成功添加目录路由: ${menu.path} -> ${menu.menuName}`)
            }
          }
          // 2. 处理顶级功能菜单 (menuType === 2，且无父级)
          else if (menu.menuType === 2 && menu.component) {
            const normalizedComp = menu.component.replace(/\.vue$/, '')
            const componentPath = `../views${normalizedComp.startsWith('/') ? '' : '/'}${normalizedComp}.vue`
            const component = dynamicRouteModules[componentPath]

            if (component) {
              router.addRoute({
                path: menu.path,
                component: Layout,
                children: [{
                  path: '',
                  component: component,
                  meta: {
                    title: menu.menuName,
                    icon: menu.icon,
                    permission: menu.permission
                  }
                }]
              })
              console.log(`✅ 成功添加顶级菜单路由: ${menu.path} -> ${menu.menuName}`)
            } else {
              console.warn(`❌ 顶级菜单组件未找到: ${componentPath}`)
            }
          }
        })

        // 兜底路由，必须在动态路由添加完后再加
        router.addRoute({ path: '/:pathMatch(.*)*', redirect: '/403' })

        userStore.dynamicRoutesAdded = true

        console.log('📝 当前所有路由:', router.getRoutes().map(r => ({
          path: r.path,
          children: r.children?.map(c => c.path)
        })))

        // 关键修复：添加路由后必须使用 replace 重新导航，以确保新路由生效
        next({ ...to, replace: true })
      } catch (error) {
        console.error('❌ 加载动态路由失败:', error)
        userStore.logout()
        next('/login')
      }
    } else {
      next()
    }
  } else {
    to.path === '/login' ? next() : next('/login')
  }
})

export default router