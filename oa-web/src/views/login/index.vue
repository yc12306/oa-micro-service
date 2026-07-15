<template>
  <div class="login-page">
    <!-- 粒子背景 -->
    <div class="particles-bg">
      <div v-for="i in 20" :key="i" class="particle" :style="particleStyle(i)"></div>
    </div>

    <el-card class="login-card" shadow="always">
      <!-- 品牌区域 -->
      <div class="brand-area">
        <div class="logo-icon">
          <el-icon :size="36"><Monitor /></el-icon>
        </div>
        <h2>OA 管理系统</h2>
        <p class="subtitle">Office Automation System</p>
      </div>

      <el-form ref="formRef" :model="form" :rules="rules" label-width="0" @keyup.enter="handleLogin">
        <el-form-item prop="username">
          <el-input
              v-model="form.username"
              placeholder="用户名 (2-20位，字母/数字/下划线)"
              prefix-icon="User"
              size="large"
              clearable
          />
        </el-form-item>
        <el-form-item prop="password">
          <el-input
              v-model="form.password"
              type="password"
              placeholder="密码 (3-20位，字母/数字/特殊字符)"
              prefix-icon="Lock"
              size="large"
              show-password
          />
        </el-form-item>
        <el-button type="primary" size="large" style="width: 100%" :loading="loading" @click="handleLogin">
          {{ loading ? '登录中...' : '登 录' }}
        </el-button>
      </el-form>

      <div class="copyright">
        Copyright © 2024-2026 OA System. All Rights Reserved.
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import type { FormInstance, FormRules } from 'element-plus'
import { Monitor } from '@element-plus/icons-vue'
import { login } from '@/api/auth'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const userStore = useUserStore()
const formRef = ref<FormInstance>()
const loading = ref(false)

const form = reactive({ username: 'admin', password: '123456' })

// ========== 增强的表单验证规则 ==========
const rules: FormRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 2, max: 20, message: '用户名长度为 2-20 位', trigger: 'blur' },
    {
      pattern: /^[a-zA-Z0-9_]+$/,
      message: '用户名只能包含字母、数字和下划线',
      trigger: 'blur'
    }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 3, max: 20, message: '密码长度为 3-20 位', trigger: 'blur' },
    {
      pattern: /^[a-zA-Z0-9!@#$%^&*()_+]+$/,
      message: '密码只能包含字母、数字和特殊字符 (!@#$%^&*()_+)',
      trigger: 'blur'
    }
  ]
}

// ========== 粒子背景样式 ==========
const particleStyle = (i: number) => {
  const size = Math.random() * 6 + 2
  return {
    width: `${size}px`,
    height: `${size}px`,
    left: `${Math.random() * 100}%`,
    top: `${Math.random() * 100}%`,
    animationDuration: `${Math.random() * 15 + 10}s`,
    animationDelay: `${Math.random() * 8}s`,
    opacity: Math.random() * 0.3 + 0.1
  }
}

// ========== 登录逻辑 ==========
async function handleLogin() {
  if (!formRef.value) return
  try {
    await formRef.value.validate()
  } catch {
    return
  }

  loading.value = true
  try {
    const res = await login(form)
    userStore.setUserInfo({
      token: res.data.token,
      userId: res.data.userId,
      username: res.data.username,
      nickname: res.data.nickname,
      deptId: res.data.deptId,
      roles: Array.from(res.data.roles || [])
    })
    localStorage.setItem('token', res.data.token)
    router.push('/')
  } catch (error) {
    console.error('登录失败:', error)
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
/* ===== 样式保持不变 ===== */
.login-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  position: relative;
  overflow: hidden;
}

.particles-bg {
  position: absolute;
  width: 100%;
  height: 100%;
  z-index: 0;
}

.particle {
  position: absolute;
  background: rgba(255, 255, 255, 0.3);
  border-radius: 50%;
  animation: floatUp linear infinite;
}

@keyframes floatUp {
  0% {
    transform: translateY(100vh) scale(0);
    opacity: 0;
  }
  50% {
    opacity: 1;
  }
  100% {
    transform: translateY(-10vh) scale(1);
    opacity: 0;
  }
}

.login-card {
  width: 400px;
  padding: 32px 28px 20px;
  background: rgba(255, 255, 255, 0.92);
  backdrop-filter: blur(12px);
  border-radius: 20px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.12);
  position: relative;
  z-index: 1;
}

.brand-area {
  text-align: center;
  margin-bottom: 28px;
}

.logo-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 56px;
  height: 56px;
  background: linear-gradient(135deg, #667eea, #764ba2);
  border-radius: 16px;
  color: #fff;
  margin-bottom: 12px;
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.3);
}

.login-card h2 {
  text-align: center;
  font-size: 22px;
  font-weight: 700;
  color: #303133;
  margin: 0 0 4px;
  letter-spacing: 1px;
}

.subtitle {
  font-size: 12px;
  color: #999;
  letter-spacing: 2px;
  margin: 0;
  text-transform: uppercase;
}

.login-form .el-form-item {
  margin-bottom: 18px;
}

.login-form .el-input__wrapper {
  border-radius: 10px;
  transition: box-shadow 0.3s;
}

.login-form .el-input__wrapper:hover {
  box-shadow: 0 0 0 1px #667eea inset;
}

.login-form .el-input__wrapper.is-focus {
  box-shadow: 0 0 0 2px rgba(102, 126, 234, 0.2), 0 0 0 1px #667eea inset;
}

.login-form .el-button {
  height: 44px;
  font-size: 16px;
  font-weight: 600;
  letter-spacing: 2px;
  border-radius: 10px;
  background: linear-gradient(135deg, #667eea, #764ba2);
  border: none;
  transition: all 0.3s;
}

.login-form .el-button:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 24px rgba(102, 126, 234, 0.35);
}

.login-form .el-button:active:not(:disabled) {
  transform: translateY(0);
}

.login-form .el-button.is-disabled {
  opacity: 0.7;
}

.copyright {
  text-align: center;
  font-size: 12px;
  color: #bbb;
  margin-top: 18px;
  padding-top: 14px;
  border-top: 1px solid #f0f0f0;
}

@media (prefers-color-scheme: dark) {
  .login-card {
    background: rgba(26, 26, 46, 0.88);
    border-color: rgba(255, 255, 255, 0.06);
  }
  .login-card h2 {
    color: #fff;
  }
  .subtitle {
    color: #666;
  }
  .copyright {
    border-top-color: rgba(255, 255, 255, 0.05);
    color: #555;
  }
  .login-form .el-input__wrapper {
    background: rgba(255, 255, 255, 0.06);
  }
  .login-form .el-input__wrapper .el-input__inner {
    color: #fff;
  }
  .login-form .el-input__wrapper .el-input__prefix {
    color: #666;
  }
}

@media (max-width: 480px) {
  .login-card {
    width: 92%;
    padding: 24px 18px 16px;
    margin: 0 12px;
  }
}
</style>