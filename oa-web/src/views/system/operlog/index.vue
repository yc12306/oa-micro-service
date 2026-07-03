<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query">
      <el-form-item label="操作人">
        <el-input v-model="query.operName" placeholder="操作人" clearable />
      </el-form-item>
      <el-form-item label="模块">
        <el-input v-model="query.title" placeholder="模块标题" clearable />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" @click="loadData">查询</el-button>
      </el-form-item>
    </el-form>

    <el-table :data="tableData" v-loading="loading" border stripe>
      <el-table-column prop="title" label="模块" width="120" />
      <el-table-column prop="businessType" label="类型" width="80">
        <template #default="{ row }">{{ businessTypeMap[row.businessType] || '其它' }}</template>
      </el-table-column>
      <el-table-column prop="operName" label="操作人" width="100" />
      <el-table-column prop="requestMethod" label="请求方式" width="90" />
      <el-table-column prop="operUrl" label="请求URL" show-overflow-tooltip />
      <el-table-column prop="operIp" label="IP" width="130" />
      <el-table-column prop="status" label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.status === 0 ? 'success' : 'danger'">{{ row.status === 0 ? '正常' : '异常' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="operTime" label="操作时间" width="170" />
    </el-table>
  </el-card>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { listOperLogs, type OperLogVO } from '@/api/operlog'

const loading = ref(false)
const tableData = ref<OperLogVO[]>([])
const query = reactive({ operName: '', title: '' })
const businessTypeMap: Record<number, string> = {
  0: '其它', 1: '新增', 2: '修改', 3: '删除', 4: '授权', 5: '导出', 6: '导入', 7: '强退', 8: '清空'
}

async function loadData() {
  loading.value = true
  try {
    const res = await listOperLogs({
      operName: query.operName || undefined,
      title: query.title || undefined
    })
    tableData.value = res.data
  } finally {
    loading.value = false
  }
}

onMounted(loadData)
</script>
