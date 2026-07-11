<template>
  <div class="approval-detail">
    <el-card>
      <template #header>
        <div class="card-header">
          <h2>{{ approval.title }}</h2>
          <el-tag :type="getStatusType(approval.status)">
            {{ getStatusLabel(approval.status) }}
          </el-tag>
        </div>
      </template>

      <div class="detail-info">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="申请类型">
            {{ approval.type === 'leave' ? '请假' : '报销' }}
          </el-descriptions-item>
          <el-descriptions-item label="申请人">
            {{ approval.applicantName || '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="部门">
            {{ approval.deptName || '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="申请时间">
            {{ approval.createTime || '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="事由" :span="2">
            {{ approval.reason || '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="审批人" v-if="approval.status !== 0">
            {{ approval.approverName || '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="审批时间" v-if="approval.status !== 0">
            {{ approval.approveTime || '-' }}
          </el-descriptions-item>
          <el-descriptions-item label="审批意见" v-if="approval.status !== 0" :span="2">
            {{ approval.approveRemark || '-' }}
          </el-descriptions-item>
        </el-descriptions>
      </div>

      <template #footer>
        <el-button @click="router.back()">返回</el-button>
      </template>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getApprovalDetail } from '@/api/approval'

const route = useRoute()
const router = useRouter()

const approval = ref({
  id: 0,
  title: '',
  type: '',
  status: 0,
  reason: '',
  applicantName: '',
  deptName: '',
  approverName: '',
  approveTime: '',
  approveRemark: '',
  createTime: ''
})

const getStatusType = (status: number) => {
  const map: Record<number, string> = {
    0: 'info',
    1: 'success',
    2: 'danger',
    3: 'warning'
  }
  return map[status] || 'info'
}

const getStatusLabel = (status: number) => {
  const map: Record<number, string> = {
    0: '待审批',
    1: '已通过',
    2: '已驳回',
    3: '已撤销'
  }
  return map[status] || '未知'
}

const fetchDetail = async () => {
  const id = Number(route.params.id)
  if (!id) {
    ElMessage.error('参数错误')
    router.push('/approval')
    return
  }

  try {
    const { data } = await getApprovalDetail(id)
    approval.value = data
  } catch (error: any) {
    ElMessage.error(error.message || '获取详情失败')
    router.push('/approval')
  }
}

onMounted(() => {
  fetchDetail()
})
</script>

<style scoped>
.approval-detail {
  padding: 20px;
  max-width: 900px;
  margin: 0 auto;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-header h2 {
  margin: 0;
  font-size: 20px;
}

.detail-info {
  margin-top: 20px;
}
</style>