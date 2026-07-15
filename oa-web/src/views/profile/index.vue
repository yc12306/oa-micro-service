<template>
  <div class="profile-container">
    <el-row :gutter="20">
      <el-col :span="8">
        <el-card shadow="never" class="user-card">
          <div class="avatar-wrapper">
            <el-avatar :size="80" :icon="UserFilled" />
          </div>
          <div class="user-name">{{ profile.username }}</div>
          <div class="user-role">{{ profile.roleNames?.join(', ') || '无角色' }}</div>
          <div class="user-dept">{{ profile.deptName || '未分配部门' }}</div>
        </el-card>
      </el-col>

      <el-col :span="16">
        <el-tabs v-model="activeTab">
          <el-tab-pane label="个人信息" name="info">
            <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
              <el-form-item label="用户名">
                <el-input v-model="form.username" disabled />
              </el-form-item>
              <el-form-item label="昵称" prop="nickname">
                <el-input v-model="form.nickname" />
              </el-form-item>
              <el-form-item label="邮箱" prop="email">
                <el-input v-model="form.email" />
              </el-form-item>
              <el-form-item label="手机号" prop="phone">
                <el-input v-model="form.phone" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleUpdateProfile">保存修改</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>

          <el-tab-pane label="修改密码" name="password">
            <el-form ref="pwdFormRef" :model="pwdForm" :rules="pwdRules" label-width="100px">
              <el-form-item label="当前密码" prop="oldPassword">
                <el-input
                    v-model="pwdForm.oldPassword"
                    type="password"
                    show-password
                    placeholder="请输入当前密码"
                />
              </el-form-item>

              <el-form-item label="新密码" prop="newPassword">
                <el-input
                    v-model="pwdForm.newPassword"
                    type="password"
                    show-password
                    placeholder="3-20位，必须包含字母和数字"
                />
                <!-- 密码强度指示器 -->
                <div class="pwd-strength" v-if="pwdForm.newPassword">
                  <div class="pwd-strength-bar">
                    <div
                        class="pwd-strength-inner"
                        :style="{ width: pwdStrength.percent + '%', background: pwdStrength.color }"
                    ></div>
                  </div>
                  <span class="pwd-strength-text" :style="{ color: pwdStrength.color }">
                    {{ pwdStrength.text }}
                  </span>
                </div>
              </el-form-item>

              <el-form-item label="确认密码" prop="confirmPassword">
                <el-input
                    v-model="pwdForm.confirmPassword"
                    type="password"
                    show-password
                    placeholder="请再次输入新密码"
                />
              </el-form-item>

              <el-form-item>
                <el-button type="primary" @click="handleUpdatePassword">修改密码</el-button>
                <el-button @click="resetPasswordForm">重置</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>
        </el-tabs>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref, computed } from 'vue'
import { ElMessage, type FormInstance, type FormRules } from 'element-plus'
import { UserFilled } from '@element-plus/icons-vue'
import { getProfile, updateProfile, updatePassword, type PasswordUpdateRequest } from '@/api/profile'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()
const activeTab = ref('info')
const formRef = ref<FormInstance>()
const pwdFormRef = ref<FormInstance>()

// ========== 个人信息数据 ==========
const profile = reactive({
  username: '',
  nickname: '',
  email: '',
  phone: '',
  deptName: '',
  roleNames: [] as string[]
})

const form = reactive({
  username: '',
  nickname: '',
  email: '',
  phone: ''
})

// ========== 密码表单数据 ==========
const pwdForm = reactive({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

// ========== 个人信息验证规则 ==========
const rules: FormRules = {
  nickname: [{ required: true, message: '请输入昵称', trigger: 'blur' }],
  email: [{ type: 'email', message: '请输入正确的邮箱格式', trigger: 'blur' }],
  phone: [{ pattern: /^1[3-9]\d{9}$/, message: '请输入正确的手机号', trigger: 'blur' }]
}

// ========== 密码强度计算 ==========
const pwdStrength = computed(() => {
  const pwd = pwdForm.newPassword
  if (!pwd) return { percent: 0, color: '#e6e6e6', text: '' }

  let score = 0
  if (/[a-zA-Z]/.test(pwd)) score += 1
  if (/[0-9]/.test(pwd)) score += 1
  if (pwd.length >= 8) score += 1

  if (score === 1) return { percent: 33, color: '#F56C6C', text: '弱' }
  if (score === 2) return { percent: 66, color: '#E6A23C', text: '中' }
  if (score === 3) return { percent: 100, color: '#67C23A', text: '强' }
  return { percent: 0, color: '#e6e6e6', text: '' }
})

// ========== 密码自定义验证函数 ==========
const validateNewPassword = (_: any, value: string, callback: any) => {
  if (!value) {
    return callback(new Error('请输入新密码'))
  }
  if (value.length < 3) {
    return callback(new Error('密码长度不能少于3位'))
  }
  if (value.length > 20) {
    return callback(new Error('密码长度不能超过20位'))
  }
  if (!/[a-zA-Z]/.test(value)) {
    return callback(new Error('密码必须包含字母 (a-zA-Z)'))
  }
  if (!/[0-9]/.test(value)) {
    return callback(new Error('密码必须包含数字 (0-9)'))
  }
  if (!/^[a-zA-Z0-9]+$/.test(value)) {
    return callback(new Error('密码不能包含特殊字符，只允许字母和数字'))
  }
  callback()
}

// ========== 密码验证规则 ==========
const pwdRules: FormRules = {
  oldPassword: [
    { required: true, message: '请输入当前密码', trigger: 'blur' }
  ],
  newPassword: [
    { required: true, validator: validateNewPassword, trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, message: '请确认密码', trigger: 'blur' },
    {
      validator: (_: any, value: string, cb: any) => {
        if (value !== pwdForm.newPassword) {
          cb(new Error('两次密码输入不一致'))
        } else {
          cb()
        }
      },
      trigger: 'blur'
    }
  ]
}

// ========== 加载个人信息 ==========
async function loadProfile() {
  try {
    const res = await getProfile()
    const data = res.data
    Object.assign(profile, data)
    form.username = data.username || ''
    form.nickname = data.nickname || ''
    form.email = data.email || ''
    form.phone = data.phone || ''
  } catch (error) {
    ElMessage.error('加载个人信息失败')
  }
}

// ========== 更新个人信息 ==========
async function handleUpdateProfile() {
  if (!formRef.value) return
  try {
    await formRef.value.validate()
    await updateProfile(form)
    ElMessage.success('个人信息修改成功')
    await loadProfile()
    // 更新 Store 中的昵称
    userStore.nickname = form.nickname
  } catch (error) {
    ElMessage.error('修改失败，请检查输入')
  }
}

// ========== 修改密码 ==========
async function handleUpdatePassword() {
  if (!pwdFormRef.value) return

  try {
    await pwdFormRef.value.validate()
  } catch {
    return
  }

  try {
    const data: PasswordUpdateRequest = {
      oldPassword: pwdForm.oldPassword,
      newPassword: pwdForm.newPassword
    }
    await updatePassword(data)
    ElMessage.success('密码修改成功，请重新登录')

    // 清空表单
    resetPasswordForm()

    // 3秒后跳转到登录页
    setTimeout(() => {
      localStorage.removeItem('token')
      window.location.href = '/login'
    }, 2000)
  } catch (error: any) {
    ElMessage.error(error.message || '密码修改失败，请检查当前密码是否正确')
  }
}

// ========== 重置密码表单 ==========
function resetPasswordForm() {
  pwdForm.oldPassword = ''
  pwdForm.newPassword = ''
  pwdForm.confirmPassword = ''
  pwdFormRef.value?.clearValidate()
}

// ========== 生命周期 ==========
onMounted(() => {
  loadProfile()
})
</script>

<style scoped>
.profile-container {
  padding: 20px;
}

.user-card {
  text-align: center;
  padding: 20px 0;
}

.avatar-wrapper {
  margin-bottom: 16px;
}

.user-name {
  font-size: 18px;
  font-weight: bold;
  color: #303133;
}

.user-role {
  font-size: 14px;
  color: #409EFF;
  margin: 4px 0;
}

.user-dept {
  font-size: 14px;
  color: #909399;
}

/* ===== 密码强度指示器 ===== */
.pwd-strength {
  width: 100%;
  display: flex;
  align-items: center;
  margin-top: 8px;
}

.pwd-strength-bar {
  flex: 1;
  height: 6px;
  background: #e6e6e6;
  border-radius: 3px;
  overflow: hidden;
  margin-right: 10px;
}

.pwd-strength-inner {
  height: 100%;
  transition: all 0.3s ease;
  border-radius: 3px;
}

.pwd-strength-text {
  font-size: 12px;
  width: 24px;
  font-weight: 600;
}

/* ===== 表单样式 ===== */
.el-form-item {
  margin-bottom: 22px;
}

:deep(.el-input__wrapper) {
  border-radius: 8px;
}

/* ===== 暗色主题 ===== */
@media (prefers-color-scheme: dark) {
  .user-name {
    color: #e5eaf3;
  }
  .user-dept {
    color: #a8abb2;
  }
  .pwd-strength-bar {
    background: #3a3a3a;
  }
}
</style>