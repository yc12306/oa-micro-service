import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useUserStore = defineStore('user', () => {
  const token = ref(localStorage.getItem('token') || '')
  const userId = ref(Number(localStorage.getItem('userId') || 0))
  const username = ref(localStorage.getItem('username') || '')
  const nickname = ref(localStorage.getItem('nickname') || '')
  const deptId = ref(Number(localStorage.getItem('deptId') || 0))
  const roles = ref<string[]>(JSON.parse(localStorage.getItem('roles') || '[]'))

  const isAdmin = computed(() => roles.value.includes('admin'))

  function setUserInfo(data: {
    token: string
    userId: number
    username: string
    nickname: string
    deptId: number
    roles: string[]
  }) {
    token.value = data.token
    userId.value = data.userId
    username.value = data.username
    nickname.value = data.nickname
    deptId.value = data.deptId
    roles.value = data.roles
    localStorage.setItem('token', data.token)
    localStorage.setItem('userId', String(data.userId))
    localStorage.setItem('username', data.username)
    localStorage.setItem('nickname', data.nickname)
    localStorage.setItem('deptId', String(data.deptId))
    localStorage.setItem('roles', JSON.stringify(data.roles))
  }

  function clear() {
    token.value = ''
    userId.value = 0
    username.value = ''
    nickname.value = ''
    deptId.value = 0
    roles.value = []
    localStorage.clear()
  }

  return { token, userId, username, nickname, deptId, roles, isAdmin, setUserInfo, clear }
})
