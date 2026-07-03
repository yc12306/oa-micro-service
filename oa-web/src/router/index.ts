import { createRouter, createWebHistory } from 'vue-router'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/login',
      component: () => import('@/views/login/index.vue')
    },
    {
      path: '/',
      component: () => import('@/views/layout/index.vue'),
      redirect: '/user',
      children: [
        { path: 'user', component: () => import('@/views/system/user/index.vue'), meta: { title: '用户管理' } },
        { path: 'role', component: () => import('@/views/system/role/index.vue'), meta: { title: '角色管理' } },
        { path: 'dept', component: () => import('@/views/system/dept/index.vue'), meta: { title: '部门管理' } },
        { path: 'operlog', component: () => import('@/views/system/operlog/index.vue'), meta: { title: '操作日志' } }
      ]
    }
  ]
})

router.beforeEach((to, _from, next) => {
  const token = localStorage.getItem('token')
  if (to.path !== '/login' && !token) {
    next('/login')
  } else if (to.path === '/login' && token) {
    next('/')
  } else {
    next()
  }
})

export default router
