<template>
  <div class="notice-container">
    <el-card>
      <template #header>
        <div class="card-header">
          <span class="card-title">公告列表</span>
          <el-button
              v-if="isAdmin"
              type="primary"
              @click="handleAdd"
          >
            <el-icon><Plus /></el-icon>
            发布公告
          </el-button>
        </div>
      </template>

      <!-- 搜索区域 -->
      <div class="search-area">
        <el-form :inline="true" :model="queryParams">
          <el-form-item label="标题">
            <el-input
                v-model="queryParams.title"
                placeholder="请输入标题"
                clearable
                @keyup.enter="handleSearch"
            />
          </el-form-item>
          <el-form-item label="类型">
            <el-select v-model="queryParams.type" placeholder="请选择类型" clearable>
              <el-option label="通知" value="notice" />
              <el-option label="公告" value="announcement" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="handleSearch">查询</el-button>
            <el-button @click="resetQuery">重置</el-button>
          </el-form-item>
        </el-form>
      </div>

      <!-- 表格 -->
      <el-table
          :data="tableData"
          border
          v-loading="loading"
          style="width: 100%"
      >
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="title" label="标题" min-width="200">
          <template #default="{ row }">
            <el-link type="primary" @click="handleView(row.id)">
              {{ row.title }}
            </el-link>
          </template>
        </el-table-column>
        <el-table-column prop="type" label="类型" width="100">
          <template #default="{ row }">
            <el-tag :type="row.type === 'notice' ? 'primary' : 'success'">
              {{ row.type === 'notice' ? '通知' : '公告' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'info'">
              {{ row.status === 1 ? '已发布' : '草稿' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="180" />
        <el-table-column prop="publishTime" label="发布时间" width="180">
          <template #default="{ row }">
            {{ row.publishTime || '-' }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="280" fixed="right">
          <template #default="{ row }">
            <!-- 管理员操作 -->
            <template v-if="isAdmin">
              <el-button type="primary" link @click="handleEdit(row)">
                编辑
              </el-button>
              <el-button
                  v-if="row.status === 0"
                  type="success"
                  link
                  @click="handlePublish(row)"
              >
                发布
              </el-button>
              <el-button
                  v-if="row.status === 1"
                  type="warning"
                  link
                  @click="handleUnpublish(row)"
              >
                撤回
              </el-button>
              <el-button type="danger" link @click="handleDelete(row)">
                删除
              </el-button>
            </template>
            <!-- 普通用户只能查看 -->
            <template v-else>
              <el-button type="primary" link @click="handleView(row.id)">
                查看
              </el-button>
            </template>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <div class="pagination">
        <el-pagination
            v-model:current-page="queryParams.current"
            v-model:page-size="queryParams.size"
            :total="total"
            :page-sizes="[10, 20, 50, 100]"
            layout="total, sizes, prev, pager, next, jumper"
            @size-change="handleSizeChange"
            @current-change="handleCurrentChange"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import { getNoticeList, deleteNotice, publishNotice, unpublishNotice } from '@/api/notice'
import type { Notice } from '@/api/notice'

const router = useRouter()
const userStore = useUserStore()
const loading = ref(false)

// 判断是否为管理员
const isAdmin = computed(() => userStore.roles.includes('admin'))

// 查询参数
const queryParams = ref({
  current: 1,
  size: 10,
  title: '',
  type: ''
})

const tableData = ref<Notice[]>([])
const total = ref(0)

// 获取列表数据
const getList = async () => {
  loading.value = true
  try {
    const { data } = await getNoticeList(queryParams.value)
    tableData.value = data.records || []
    total.value = data.total || 0
  } finally {
    loading.value = false
  }
}

// 搜索
const handleSearch = () => {
  queryParams.value.current = 1
  getList()
}

// 重置查询
const resetQuery = () => {
  queryParams.value = {
    current: 1,
    size: 10,
    title: '',
    type: ''
  }
  getList()
}

// 分页
const handleSizeChange = (val: number) => {
  queryParams.value.size = val
  getList()
}

const handleCurrentChange = (val: number) => {
  queryParams.value.current = val
  getList()
}

// 新增公告
const handleAdd = () => {
  router.push('/notice/editor')
}

// 查看公告详情
const handleView = (id: number) => {
  router.push(`/notice/detail/${id}`)
}

// 编辑公告
const handleEdit = (row: Notice) => {
  router.push(`/notice/editor?id=${row.id}`)
}

// 发布公告（草稿→发布）
const handlePublish = async (row: Notice) => {
  try {
    await ElMessageBox.confirm(`确认发布公告「${row.title}」吗？`, '提示', {
      type: 'info'
    })
    await publishNotice(row.id)
    ElMessage.success('发布成功')
    getList()
  } catch {
    // 用户取消
  }
}

// 撤回公告（发布→草稿）
const handleUnpublish = async (row: Notice) => {
  try {
    await ElMessageBox.confirm(`确认撤回公告「${row.title}」吗？`, '提示', {
      type: 'warning'
    })
    await unpublishNotice(row.id)
    ElMessage.success('已撤回')
    getList()
  } catch {
    // 用户取消
  }
}

// 删除公告
const handleDelete = async (row: Notice) => {
  try {
    await ElMessageBox.confirm(`确认删除公告「${row.title}」吗？`, '提示', {
      type: 'warning'
    })
    await deleteNotice(row.id)
    ElMessage.success('删除成功')
    getList()
  } catch {
    // 用户取消
  }
}

onMounted(() => {
  getList()
})
</script>

<style scoped>
.notice-container {
  padding: 20px;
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

.search-area {
  margin-bottom: 20px;
}

.pagination {
  margin-top: 20px;
  display: flex;
  justify-content: flex-end;
}

/* 表格操作按钮间距 */
.el-button + .el-button {
  margin-left: 0;
}
</style>