<template>
  <div class="app-container">
    <!-- 今日考勤状态 -->
    <el-card shadow="hover" style="margin-bottom: 20px;">
      <template #header>
        <span style="font-weight: 600; font-size: 16px;">今日考勤</span>
      </template>
      <div style="text-align: center; padding: 10px 0;">
        <div style="font-size: 14px; color: #909399; margin-bottom: 15px;">
          当前时间：{{ currentTime }}
        </div>
        <div style="font-size: 20px; font-weight: 600; margin-bottom: 20px; color: #409EFF;">
          打卡状态：{{ statusText }}
        </div>
        <div style="display: flex; justify-content: center; gap: 20px;">
          <el-button
              type="primary"
              size="large"
              @click="handleCheckIn"
              :disabled="hasCheckIn"
          >
            上班打卡
          </el-button>
          <el-button
              type="success"
              size="large"
              @click="handleCheckOut"
              :disabled="!hasCheckIn || hasCheckOut"
          >
            下班打卡
          </el-button>
        </div>
      </div>
    </el-card>

    <!-- 打卡记录 -->
    <el-card shadow="hover">
      <template #header>
        <span style="font-weight: 600; font-size: 16px;">打卡记录</span>
      </template>
      <el-table :data="records" border v-loading="loading">
        <!-- 🔥 打卡人列：管理员或经理显示 -->
        <el-table-column
            v-if="showUserColumn"
            prop="username"
            label="打卡人"
            width="120"
        >
          <template #default="{ row }">
            {{ row.username || row.nickname || '未知用户' }}
          </template>
        </el-table-column>
        <el-table-column prop="checkDate" label="日期" width="120" />
        <el-table-column prop="checkInTime" label="上班时间" width="180">
          <template #default="{ row }">
            {{ row.checkInTime || '-' }}
          </template>
        </el-table-column>
        <el-table-column prop="checkOutTime" label="下班时间" width="180">
          <template #default="{ row }">
            {{ row.checkOutTime || '-' }}
          </template>
        </el-table-column>
        <el-table-column prop="statusText" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="getStatusTagType(row.status)">
              {{ row.statusText || getStatusText(row.status) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="lateMinutes" label="迟到(分钟)" width="120">
          <template #default="{ row }">
            {{ row.lateMinutes || 0 }}
          </template>
        </el-table-column>
        <el-table-column prop="workHours" label="工作时长(小时)" width="150">
          <template #default="{ row }">
            {{ row.workHours || '-' }}
          </template>
        </el-table-column>
      </el-table>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onBeforeUnmount, computed } from 'vue'
import { useUserStore } from '@/stores/user'
import { ElMessage } from 'element-plus'
import { checkIn, checkOut, getTodayStatus, getAttendanceRecord } from '@/api/attendance'

const userStore = useUserStore()
const loading = ref(false)
const currentTime = ref('')
const statusText = ref('未打卡')
const hasCheckIn = ref(false)
const hasCheckOut = ref(false)
const records = ref([])
let timer: any = null

// 🔥 是否显示打卡人列（管理员或经理显示）
const showUserColumn = computed(() => {
  return userStore.roles.includes('admin') || userStore.roles.includes('manager')
})

// 获取状态标签类型
const getStatusTagType = (status: number) => {
  const map: Record<number, string> = {
    0: 'info',
    1: 'success',
    2: 'warning',
    3: 'danger',
    4: 'danger'
  }
  return map[status] || 'info'
}

// 获取状态文本（备用）
const getStatusText = (status: number) => {
  const map: Record<number, string> = {
    0: '未打卡',
    1: '正常',
    2: '迟到',
    3: '早退',
    4: '缺勤'
  }
  return map[status] || '未知'
}

onMounted(() => {
  timer = setInterval(() => {
    currentTime.value = new Date().toLocaleString()
  }, 1000)
  fetchTodayStatus()
  fetchRecords()
})

onBeforeUnmount(() => {
  if (timer) clearInterval(timer)
})

const fetchTodayStatus = async () => {
  try {
    const res = await getTodayStatus()
    if (res.data) {
      hasCheckIn.value = !!res.data.checkInTime
      hasCheckOut.value = !!res.data.checkOutTime
      statusText.value = ['未打卡', '正常', '迟到', '早退', '缺勤'][res.data.status] || '未知'
    }
  } catch (error) {
    console.error('获取今日状态失败:', error)
  }
}

const fetchRecords = async () => {
  loading.value = true
  try {
    const res = await getAttendanceRecord()
    if (res.data) {
      records.value = res.data
    }
  } finally {
    loading.value = false
  }
}

const handleCheckIn = async () => {
  try {
    await checkIn()
    ElMessage.success('上班打卡成功')
    await fetchTodayStatus()
    await fetchRecords()
  } catch (error: any) {
    ElMessage.error(error.message || '打卡失败')
  }
}

const handleCheckOut = async () => {
  try {
    await checkOut()
    ElMessage.success('下班打卡成功')
    await fetchTodayStatus()
    await fetchRecords()
  } catch (error: any) {
    ElMessage.error(error.message || '打卡失败')
  }
}
</script>

<style scoped>
.app-container {
  padding: 20px;
}
</style>