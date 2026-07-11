<template>
  <div class="notice-editor">
    <el-card>
      <template #header>
        <div class="card-header">
          <span class="card-title">{{ isEdit ? '编辑公告' : '发布公告' }}</span>
        </div>
      </template>

      <el-form
          ref="formRef"
          :model="formData"
          :rules="rules"
          label-width="80px"
      >
        <el-form-item label="标题" prop="title">
          <el-input
              v-model="formData.title"
              placeholder="请输入公告标题"
              maxlength="200"
              show-word-limit
          />
        </el-form-item>

        <el-form-item label="类型" prop="type">
          <el-radio-group v-model="formData.type">
            <el-radio-button label="notice">通知</el-radio-button>
            <el-radio-button label="announcement">公告</el-radio-button>
          </el-radio-group>
        </el-form-item>

        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="formData.status">
            <el-radio-button :label="0">草稿</el-radio-button>
            <el-radio-button :label="1">立即发布</el-radio-button>
          </el-radio-group>
        </el-form-item>

        <el-form-item label="内容" prop="content">
          <el-input
              v-model="formData.content"
              type="textarea"
              :rows="12"
              placeholder="请输入公告内容"
              maxlength="5000"
              show-word-limit
          />
        </el-form-item>

        <el-form-item>
          <el-button type="primary" :loading="submitting" @click="handleSubmit">
            {{ isEdit ? '保存' : '发布' }}
          </el-button>
          <el-button @click="handleCancel">取消</el-button>
        </el-form-item>
      </el-form>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { createNotice, updateNotice, getNoticeDetail } from '@/api/notice'
import type { Notice } from '@/api/notice'

const route = useRoute()
const router = useRouter()
const formRef = ref()
const submitting = ref(false)

// 判断是否为编辑模式
const isEdit = computed(() => !!route.query.id)

// 表单数据
const formData = ref({
  id: undefined as number | undefined,
  title: '',
  type: 'notice',
  status: 1,
  content: ''
})

// 表单验证规则
const rules = {
  title: [
    { required: true, message: '请输入公告标题', trigger: 'blur' }
  ],
  type: [
    { required: true, message: '请选择公告类型', trigger: 'change' }
  ],
  content: [
    { required: true, message: '请输入公告内容', trigger: 'blur' },
    { min: 10, message: '内容至少10个字符', trigger: 'blur' }
  ]
}

// 提交表单
const handleSubmit = async () => {
  await formRef.value.validate()

  submitting.value = true
  try {
    const data = {
      title: formData.value.title,
      type: formData.value.type,
      status: formData.value.status,
      content: formData.value.content
    }

    if (isEdit.value) {
      await updateNotice({
        id: formData.value.id,
        ...data
      })
      ElMessage.success('公告更新成功！')
    } else {
      await createNotice(data)
      ElMessage.success('公告发布成功！')
    }
    router.push('/notice')
  } catch (error) {
    console.error('提交失败:', error)
    ElMessage.error('操作失败，请重试')
  } finally {
    submitting.value = false
  }
}

// 取消
const handleCancel = () => {
  router.back()
}

// 获取公告详情（编辑时）
const fetchDetail = async () => {
  if (!isEdit.value) return

  const id = Number(route.query.id)
  if (!id) {
    ElMessage.error('参数错误')
    router.push('/notice')
    return
  }

  try {
    const { data } = await getNoticeDetail(id)
    formData.value = {
      id: data.id,
      title: data.title,
      type: data.type || 'notice',
      status: data.status,
      content: data.content
    }
  } catch (error: any) {
    console.error('获取公告详情失败:', error)
    ElMessage.error(error.message || '获取公告详情失败')
  }
}

onMounted(() => {
  fetchDetail()
})
</script>

<style scoped>
.notice-editor {
  padding: 20px;
  max-width: 800px;
  margin: 0 auto;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-title {
  font-weight: 600;
  font-size: 16px;
}

:deep(.el-textarea__inner) {
  min-height: 200px;
  font-family: 'Microsoft YaHei', 'PingFang SC', Arial, sans-serif;
  line-height: 1.8;
}

:deep(.el-input__wrapper) {
  width: 100%;
}

:deep(.el-form-item) {
  margin-bottom: 22px;
}
</style>