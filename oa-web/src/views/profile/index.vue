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
                <el-input v-model="pwdForm.oldPassword" type="password" show-password />
              </el-form-item>
              <el-form-item label="新密码" prop="newPassword">
                <el-input v-model="pwdForm.newPassword" type="password" show-password />
              </el-form-item>
              <el-form-item label="确认密码" prop="confirmPassword">
                <el-input v-model="pwdForm.confirmPassword" type="password" show-password />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" @click="handleUpdatePassword">修改密码</el-button>
              </el-form-item>
            </el-form>
          </el-tab-pane>
        </el-tabs>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, type FormInstance, type FormRules } from 'element-plus'
import { UserFilled } from '@element-plus/icons-vue'
import { getProfile, updateProfile, updatePassword, type PasswordUpdateRequest } from '@/api/profile'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()
const activeTab = ref('info')
const formRef = ref<FormInstance>()
const pwdFormRef = ref<FormInstance>()
const profile = reactive({ username: '', nickname: '', email: '', phone: '', deptName: '', roleNames: [] as string[] })

const form = reactive({
  username: '',
  nickname: '',
  email: '',
  phone: ''
})

const rules: FormRules = {
  nickname: [{ required: true, message: '请输入昵称', trigger: 'blur' }]
}

const pwdForm = reactive({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

const pwdRules: FormRules = {
  oldPassword: [{ required: true, message: '请输入当前密码', trigger: 'blur' }],
  newPassword: [{ required: true, message: '请输入新密码', trigger: 'blur' }],
  confirmPassword: [
    { required: true, message: '请确认密码', trigger: 'blur' },
    { validator: (_: any, value: string, cb: any) => {
        if (value !== pwdForm.newPassword) {
          cb(new Error('两次密码输入不一致'))
        } else {
          cb()
        }
      }, trigger: 'blur' }
  ]
}

async function loadProfile() {
  const res = await getProfile()
  const data = res.data
  Object.assign(profile, data)
  form.username = data.username || ''
  form.nickname = data.nickname || ''
  form.email = data.email || ''
  form.phone = data.phone || ''
}

async function handleUpdateProfile() {
  await formRef.value?.validate()
  await updateProfile(form)
  ElMessage.success('个人信息修改成功')
  loadProfile()
  userStore.nickname = form.nickname
}

async function handleUpdatePassword() {
  await pwdFormRef.value?.validate()
  const data: PasswordUpdateRequest = {
    oldPassword: pwdForm.oldPassword,
    newPassword: pwdForm.newPassword
  }
  await updatePassword(data)
  ElMessage.success('密码修改成功')
  pwdForm.oldPassword = ''
  pwdForm.newPassword = ''
  pwdForm.confirmPassword = ''
}

onMounted(loadProfile)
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
</style>