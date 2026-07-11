<template>
  <div class="notice-detail">
    <el-card>
      <template #header>
        <div class="card-header">
          <h2>{{ notice.title }}</h2>
          <el-tag :type="notice.type === 'notice' ? 'primary' : 'success'">
            {{ notice.type === 'notice' ? '通知' : '公告' }}
          </el-tag>
        </div>
        <div class="meta-info">
          <span>发布时间：{{ notice.publishTime || notice.createTime || '-' }}</span>
          <span style="margin-left: 20px;">状态：{{ notice.status === 1 ? '已发布' : '草稿' }}</span>
        </div>
      </template>

      <div class="notice-content" v-html="notice.content"></div>

      <template #footer>
        <el-button @click="router.back()">返回</el-button>
        <el-button v-if="isAdmin" type="primary" @click="handleEdit">编辑</el-button>
        <el-button v-if="isAdmin" type="danger" @click="handleDelete">删除</el-button>
      </template>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getNoticeDetail, deleteNotice } from '@/api/notice'

const route = useRoute()
const router = useRouter()
const userStore = useUserStore()
const isAdmin = computed(() => userStore.roles.includes('admin'))

const notice = ref({
  id: 0,
  title: '',
  type: 'notice',
  status: 0,
  content: '',
  publishTime: '',
  createTime: ''
})

const fetchDetail = async () => {
  const id = Number(route.params.id)
  if (!id) {
    ElMessage.error('参数错误')
    router.push('/notice')
    return
  }

  try {
    const { data } = await getNoticeDetail(id)
    notice.value = data
  } catch (error: any) {
    ElMessage.error(error.message || '获取公告详情失败')
    router.push('/notice')
  }
}

const handleEdit = () => {
  router.push(`/notice/editor?id=${notice.value.id}`)
}

const handleDelete = async () => {
  try {
    await ElMessageBox.confirm('确认删除该公告吗？', '提示', { type: 'warning' })
    await deleteNotice(notice.value.id)
    ElMessage.success('删除成功')
    router.push('/notice')
  } catch {
    // 用户取消
  }
}

onMounted(() => {
  fetchDetail()
})
</script>

<style scoped>
.notice-detail {
  padding: 20px;
  max-width: 900px;
  margin: 0 auto;
}

.card-header h2 {
  margin: 0 0 10px 0;
  font-size: 22px;
  color: #303133;
}

.meta-info {
  color: #909399;
  font-size: 14px;
  padding-bottom: 15px;
  border-bottom: 1px solid #EBEEF5;
}

.notice-content {
  padding: 20px 0;
  line-height: 2;
  font-size: 15px;
  color: #303133;
  min-height: 200px;
}
</style>