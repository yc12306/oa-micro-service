<template>
  <div class="app-container">
    <el-card shadow="hover">
      <template #header>
        <div style="display: flex; justify-content: space-between; align-items: center;">
          <span>审批管理</span>
          <el-button type="primary" @click="showApplyDialog = true">提交申请</el-button>
        </div>
      </template>

      <!-- 搜索区域 -->
      <div class="search-area">
        <el-form :inline="true" :model="queryParams">
          <el-form-item label="申请类型">
            <el-select v-model="queryParams.type" placeholder="请选择" clearable>
              <el-option label="请假" value="leave" />
              <el-option label="报销" value="expense" />
            </el-select>
          </el-form-item>
          <el-form-item label="状态">
            <el-select v-model="queryParams.status" placeholder="请选择" clearable>
              <el-option label="待审批" :value="0" />
              <el-option label="已通过" :value="1" />
              <el-option label="已驳回" :value="2" />
              <el-option label="已撤销" :value="3" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="handleSearch">查询</el-button>
            <el-button @click="resetQuery">重置</el-button>
          </el-form-item>
        </el-form>
      </div>

      <!-- 表格 -->
      <el-table :data="tableData" border v-loading="loading">
        <el-table-column prop="title" label="标题" min-width="120" />

        <el-table-column prop="type" label="类型" width="100">
          <template #default="{ row }">
            <el-tag :type="row.type === 'leave' ? 'primary' : 'success'">
              {{ row.type === 'leave' ? '请假' : '报销' }}
            </el-tag>
          </template>
        </el-table-column>

        <!-- 🔥 申请人列 -->
        <el-table-column prop="applicantName" label="申请人" width="100">
          <template #default="{ row }">
            {{ row.applicantName || row.applicantNickname || '-' }}
          </template>
        </el-table-column>

        <!-- 🔥 所属部门列 -->
        <el-table-column prop="deptName" label="所属部门" width="120">
          <template #default="{ row }">
            {{ row.deptName || '-' }}
          </template>
        </el-table-column>

        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="getStatusType(row.status)">
              {{ getStatusLabel(row.status) }}
            </el-tag>
          </template>
        </el-table-column>

        <el-table-column prop="createTime" label="申请时间" width="170" />

        <!-- 🔥 审批信息列（审批后显示） -->
        <el-table-column label="审批信息" width="200">
          <template #default="{ row }">
            <div v-if="row.status !== 0">
              <div style="font-size: 13px;">
                <span style="color: #909399;">审批人：</span>
                <span>{{ row.approverName || row.approverNickname || '-' }}</span>
              </div>
              <div style="font-size: 13px;">
                <span style="color: #909399;">时间：</span>
                <span>{{ row.approveTime || '-' }}</span>
              </div>
              <div style="font-size: 13px;">
                <span style="color: #909399;">意见：</span>
                <span>{{ row.approveRemark || '-' }}</span>
              </div>
            </div>
            <div v-else style="color: #909399; font-size: 13px;">等待审批</div>
          </template>
        </el-table-column>

        <el-table-column label="操作" width="260" fixed="right">
          <template #default="{ row }">
            <!-- 🔥 撤销按钮：仅申请人可见，且状态为待审批 -->
            <el-button
                v-if="row.status === 0 && row.applicantId === userStore.userId"
                link
                type="warning"
                size="small"
                @click="handleRevoke(row.id)"
            >
              撤销
            </el-button>

            <!-- 🔥 审批按钮：管理员或部门经理可见，且状态为待审批 -->
            <template v-if="canApprove(row)">
              <el-button
                  link
                  type="success"
                  size="small"
                  @click="handleApprove(row, 1)"
              >
                通过
              </el-button>
              <el-button
                  link
                  type="danger"
                  size="small"
                  @click="handleApprove(row, 2)"
              >
                驳回
              </el-button>
            </template>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <div class="pagination">
        <el-pagination
            v-model:current-page="queryParams.pageNum"
            v-model:page-size="queryParams.pageSize"
            :total="total"
            :page-sizes="[10, 20, 50, 100]"
            layout="total, sizes, prev, pager, next, jumper"
            @size-change="handleSizeChange"
            @current-change="handleCurrentChange"
        />
      </div>
    </el-card>

    <!-- 提交申请对话框 -->
    <el-dialog v-model="showApplyDialog" title="提交申请" width="500px">
      <el-form :model="applyForm" label-width="80px">
        <el-form-item label="标题">
          <el-input v-model="applyForm.title" />
        </el-form-item>
        <el-form-item label="类型">
          <el-select v-model="applyForm.type" style="width: 100%;">
            <el-option label="请假" value="leave" />
            <el-option label="报销" value="expense" />
          </el-select>
        </el-form-item>
        <el-form-item label="事由">
          <el-input v-model="applyForm.reason" type="textarea" :rows="3" />
        </el-form-item>
        <el-form-item label="请假天数" v-if="applyForm.type === 'leave'">
          <el-input-number v-model="applyForm.days" :min="0.5" :step="0.5" />
        </el-form-item>
        <el-form-item label="报销金额" v-if="applyForm.type === 'expense'">
          <el-input-number v-model="applyForm.amount" :min="0" :precision="2" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="showApplyDialog = false">取消</el-button>
        <el-button type="primary" @click="submitApply">确定</el-button>
      </template>
    </el-dialog>

    <!-- 审批对话框 -->
    <el-dialog
        v-model="approvalDialogVisible"
        :title="approvalDialogTitle"
        width="450px"
    >
      <el-form :model="approvalForm" label-width="80px">
        <el-form-item label="审批意见">
          <el-input
              v-model="approvalForm.comment"
              type="textarea"
              :rows="4"
              placeholder="请输入审批意见（必填）"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="approvalDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitApprovalHandle">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, reactive } from 'vue'
import { useUserStore } from '@/stores/user'
import { getApprovalList, submitApproval, revokeApproval, handleApproval } from '@/api/approval'
import { ElMessage, ElMessageBox } from 'element-plus'

const userStore = useUserStore()
const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const showApplyDialog = ref(false)

// 查询参数
const queryParams = reactive({
  pageNum: 1,
  pageSize: 10,
  type: undefined as string | undefined,
  status: undefined as number | undefined
})

// 提交表单
const applyForm = ref({
  title: '',
  type: 'leave',
  reason: '',
  days: 1,
  amount: 0
})

// 审批对话框
const approvalDialogVisible = ref(false)
const approvalDialogTitle = ref('')
const approvalForm = ref({
  id: null as number | null,
  status: 1,
  comment: ''
})

// 🔥 判断是否可以审批
const canApprove = (row: any) => {
  if (row.status !== 0) return false
  if (userStore.roles.includes('admin')) return true
  if (userStore.roles.includes('manager') && row.deptId === userStore.deptId) return true
  return false
}

// 获取状态类型
const getStatusType = (status: number) => {
  const map: Record<number, string> = {
    0: 'info',
    1: 'success',
    2: 'danger',
    3: 'warning'
  }
  return map[status] || 'info'
}

// 获取状态标签
const getStatusLabel = (status: number) => {
  const map: Record<number, string> = {
    0: '待审批',
    1: '已通过',
    2: '已驳回',
    3: '已撤销'
  }
  return map[status] || '未知'
}

// 加载数据
const fetchList = async () => {
  loading.value = true
  try {
    const res = await getApprovalList({
      current: queryParams.pageNum,
      size: queryParams.pageSize,
      type: queryParams.type,
      status: queryParams.status
    })
    if (res.data) {
      tableData.value = res.data.records || []
      total.value = res.data.total || 0
    }
  } finally {
    loading.value = false
  }
}

// 搜索
const handleSearch = () => {
  queryParams.pageNum = 1
  fetchList()
}

// 重置查询
const resetQuery = () => {
  queryParams.type = undefined
  queryParams.status = undefined
  queryParams.pageNum = 1
  fetchList()
}

// 分页
const handleSizeChange = (val: number) => {
  queryParams.pageSize = val
  fetchList()
}

const handleCurrentChange = (val: number) => {
  queryParams.pageNum = val
  fetchList()
}

// 提交申请
const submitApply = async () => {
  const data: any = {
    title: applyForm.value.title,
    type: applyForm.value.type,
    reason: applyForm.value.reason
  }
  if (applyForm.value.type === 'leave') {
    data.days = applyForm.value.days
  }
  if (applyForm.value.type === 'expense') {
    data.amount = applyForm.value.amount
  }
  await submitApproval(data)
  ElMessage.success('提交成功')
  showApplyDialog.value = false
  applyForm.value = { title: '', type: 'leave', reason: '', days: 1, amount: 0 }
  fetchList()
}

// 撤销
const handleRevoke = async (id: number) => {
  await ElMessageBox.confirm('确定撤销此申请吗？', '提示')
  await revokeApproval(id)
  ElMessage.success('已撤销')
  fetchList()
}

// 审批
const handleApprove = (row: any, status: number) => {
  approvalDialogTitle.value = status === 1 ? '审批通过' : '审批驳回'
  approvalForm.value.id = row.id
  approvalForm.value.status = status
  approvalForm.value.comment = ''
  approvalDialogVisible.value = true
}

// 提交审批
const submitApprovalHandle = async () => {
  if (!approvalForm.value.comment) {
    ElMessage.warning('请输入审批意见')
    return
  }
  await handleApproval({
    id: approvalForm.value.id,
    status: approvalForm.value.status,
    approveRemark: approvalForm.value.comment
  })
  ElMessage.success(approvalForm.value.status === 1 ? '审批通过' : '已驳回')
  approvalDialogVisible.value = false
  fetchList()
}

onMounted(() => {
  fetchList()
})
</script>

<style scoped>
.app-container {
  padding: 20px;
}
.search-area {
  margin-bottom: 20px;
}
.pagination {
  margin-top: 20px;
  display: flex;
  justify-content: flex-end;
}
</style>