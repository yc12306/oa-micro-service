<template>
  <div class="dashboard-container">
    <!-- 统计卡片区域 -->
    <el-row :gutter="20" class="stats-row">
      <el-col :xs="24" :sm="12" :md="6" v-for="(stat, index) in stats" :key="index">
        <el-card class="stats-card" :style="{ background: stat.gradient }" @click="handleCardClick(stat)">
          <div class="stats-content">
            <div class="stats-icon">
              <el-icon><component :is="stat.icon" /></el-icon>
            </div>
            <div class="stats-info">
              <div class="stats-value">{{ stat.value }}</div>
              <div class="stats-label">{{ stat.label }}</div>
              <div class="stats-trend" v-if="stat.trend">
                <el-icon :class="stat.trend > 0 ? 'trend-up' : 'trend-down'">
                  <ArrowUp v-if="stat.trend > 0" />
                  <ArrowDown v-else />
                </el-icon>
                <span>{{ Math.abs(stat.trend) }}%</span>
              </div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 快捷操作区域 -->
    <el-row :gutter="20" class="action-row">
      <el-col :xs="24" :sm="12" :md="8">
        <el-card class="data-card">
          <template #header>
            <div class="card-header">
              <span>待审批事项</span>
              <el-button type="primary" link @click="$router.push('/approval')">查看全部</el-button>
            </div>
          </template>
          <div class="approval-list">
            <div v-for="(item, index) in pendingApprovals" :key="index" class="approval-item" @click="handleApprovalClick(item)">
              <div class="approval-title">{{ item.title }}</div>
              <div class="approval-time">{{ item.createTime }}</div>
            </div>
            <div v-if="pendingApprovals.length === 0" class="empty-text">暂无待审批事项</div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="24" :sm="12" :md="8">
        <el-card class="data-card">
          <template #header>
            <div class="card-header">
              <span>最新公告</span>
              <el-button type="primary" link @click="$router.push('/notice')">查看全部</el-button>
            </div>
          </template>
          <div class="notice-list">
            <div v-for="(item, index) in notices" :key="index" class="notice-item" @click="handleNoticeClick(item)">
              <div class="notice-title">{{ item.title }}</div>
              <div class="notice-time">{{ item.createTime }}</div>
            </div>
            <div v-if="notices.length === 0" class="empty-text">暂无公告</div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="24" :sm="12" :md="8">
        <el-card class="data-card">
          <template #header>
            <div class="card-header">
              <span>今日考勤</span>
              <el-button type="primary" link @click="$router.push('/attendance')">查看详情</el-button>
            </div>
          </template>
          <div class="attendance-status">
            <div class="status-item">
              <span>上班打卡：</span>
              <el-tag :type="hasCheckIn ? 'success' : 'danger'">
                {{ hasCheckIn ? '已打卡' : '未打卡' }}
              </el-tag>
            </div>
            <div class="status-item">
              <span>下班打卡：</span>
              <el-tag :type="hasCheckOut ? 'success' : 'danger'">
                {{ hasCheckOut ? '已打卡' : '未打卡' }}
              </el-tag>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { User, Document, Bell, Timer, ArrowUp, ArrowDown } from '@element-plus/icons-vue'
import { getDashboardStats } from '@/api/dashboard'
import { getApprovalList } from '@/api/approval'
import { getLatestNotices } from '@/api/notice'
import { getTodayStatus } from '@/api/attendance'

const router = useRouter()

// ========== 统计卡片数据 ==========
const stats = ref([
  {
    label: '用户总数',
    value: '0',
    icon: User,
    gradient: 'linear-gradient(135deg, #409EFF 0%, #3A8EE6 100%)',
    trend: 0,
    path: '/system/user'
  },
  {
    label: '待审批',
    value: '0',
    icon: Document,
    gradient: 'linear-gradient(135deg, #E6A23C 0%, #CF9236 100%)',
    trend: 0,
    path: '/approval'
  },
  {
    label: '今日公告',
    value: '0',
    icon: Bell,
    gradient: 'linear-gradient(135deg, #67C23A 0%, #5FB832 100%)',
    trend: 0,
    path: '/notice'
  },
  {
    label: '今日考勤',
    value: '0%',
    icon: Timer,
    gradient: 'linear-gradient(135deg, #F56C6C 0%, #DD6161 100%)',
    trend: 0,
    path: '/attendance'
  }
])

// ========== 待审批列表 ==========
const pendingApprovals = ref<any[]>([])

// ========== 公告列表 ==========
const notices = ref<any[]>([])

// ========== 考勤状态 ==========
const hasCheckIn = ref(false)
const hasCheckOut = ref(false)

// ========== 获取统计数据 ==========
const getStats = async () => {
  try {
    const { data } = await getDashboardStats()
    if (data) {
      stats.value[0].value = data.userTotal?.toLocaleString() || '0'
      stats.value[1].value = data.pendingApproval || '0'
      stats.value[2].value = data.todayNotice || '0'
      stats.value[3].value = `${data.todayAttendance || 0}%`
    }
  } catch (error) {
    console.error('获取统计数据失败:', error)
  }
}

// ========== 获取待审批列表 ==========
const getApprovalsList = async () => {
  try {
    const { data } = await getApprovalList({ current: 1, size: 3 })
    if (data && data.records) {
      pendingApprovals.value = data.records
          .filter((item: any) => item.status === 0)
          .slice(0, 3)
    }
  } catch (error) {
    console.error('获取待审批列表失败:', error)
  }
}

// ========== 获取公告列表 ==========
const getNoticesList = async () => {
  try {
    const { data } = await getLatestNotices(3)
    if (data) {
      notices.value = data
    }
  } catch (error) {
    console.error('获取公告列表失败:', error)
  }
}

// ========== 获取考勤状态 ==========
const getAttendance = async () => {
  try {
    const { data } = await getTodayStatus()
    if (data) {
      hasCheckIn.value = !!data.checkInTime
      hasCheckOut.value = !!data.checkOutTime
    }
  } catch (error) {
    console.error('获取考勤状态失败:', error)
  }
}

// ========== 处理卡片点击 ==========
const handleCardClick = (stat: any) => {
  if (stat.path) {
    router.push(stat.path)
  }
}

// ========== 处理审批项点击 ==========
const handleApprovalClick = (item: any) => {
  router.push(`/approval/detail/${item.id}`)
}

// ========== 处理公告项点击 ==========
const handleNoticeClick = (item: any) => {
  router.push(`/notice/detail/${item.id}`)
}

// ========== 加载所有数据 ==========
const loadData = async () => {
  await Promise.all([
    getStats(),
    getApprovalsList(),
    getNoticesList(),
    getAttendance()
  ])
}

onMounted(() => {
  loadData()
})
</script>

<style scoped>
.dashboard-container {
  padding: 20px;
}

.stats-row {
  margin-bottom: 20px;
}

.stats-card {
  border-radius: 8px;
  border: none;
  transition: all 0.3s;
  cursor: pointer;
}

.stats-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.15);
}

.stats-content {
  display: flex;
  align-items: center;
  padding: 10px;
}

.stats-icon {
  font-size: 24px;
  color: rgba(255, 255, 255, 0.9);
  margin-right: 15px;
}

.stats-info {
  flex: 1;
  color: white;
}

.stats-value {
  font-size: 28px;
  font-weight: bold;
  line-height: 1.2;
}

.stats-label {
  font-size: 14px;
  opacity: 0.9;
  margin-top: 5px;
}

.stats-trend {
  display: flex;
  align-items: center;
  margin-top: 8px;
  font-size: 12px;
}

.trend-up {
  color: #67C23A;
}

.trend-down {
  color: #F56C6C;
}

.action-row {
  margin-top: 20px;
}

.data-card {
  border-radius: 8px;
  margin-bottom: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.approval-list,
.notice-list {
  padding: 10px 0;
  min-height: 80px;
}

.approval-item,
.notice-item {
  padding: 10px 0;
  border-bottom: 1px solid #EBEEF5;
  cursor: pointer;
  transition: background-color 0.2s;
}

.approval-item:hover,
.notice-item:hover {
  background-color: #F5F7FA;
}

.approval-item:last-child,
.notice-item:last-child {
  border-bottom: none;
}

.approval-title,
.notice-title {
  font-size: 14px;
  color: #303133;
  margin-bottom: 5px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.approval-time,
.notice-time {
  font-size: 12px;
  color: #909399;
}

.empty-text {
  text-align: center;
  color: #909399;
  font-size: 14px;
  padding: 20px 0;
}

.attendance-status {
  padding: 10px 0;
}

.status-item {
  margin-bottom: 10px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.status-item:last-child {
  margin-bottom: 0;
}

@media (max-width: 768px) {
  .stats-value {
    font-size: 20px;
  }

  .stats-label {
    font-size: 12px;
  }

  .stats-icon {
    font-size: 20px;
  }
}
</style>