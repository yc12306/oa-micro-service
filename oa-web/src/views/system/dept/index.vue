<template>
  <el-card shadow="never">
    <el-button type="success" @click="openDialog()" style="margin-bottom: 16px">新增部门</el-button>

    <el-table :data="tableData" v-loading="loading" row-key="id" border default-expand-all
              :tree-props="{ children: 'children' }">
      <el-table-column prop="deptName" label="部门名称" />
      <el-table-column prop="orderNum" label="排序" width="80" />
      <el-table-column prop="leader" label="负责人" width="120" />
      <el-table-column prop="phone" label="电话" width="140" />
      <el-table-column prop="status" label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.status === 0 ? 'success' : 'danger'">
            {{ row.status === 0 ? '正常' : '停用' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="200">
        <template #default="{ row }">
          <el-button link type="primary" @click="openDialog(row, true)">编辑</el-button>
          <el-button link type="success" @click="openDialog(undefined, false, row.id)">新增下级</el-button>
          <el-button link type="danger" @click="handleDelete(row.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="450px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="上级部门" prop="parentId">
          <el-tree-select
              v-model="form.parentId"
              :data="parentTree"
              :props="{ label: 'deptName', value: 'id', children: 'children' }"
              check-strictly
              style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="部门名称" prop="deptName"><el-input v-model="form.deptName" /></el-form-item>
        <el-form-item label="排序"><el-input-number v-model="form.orderNum" :min="0" /></el-form-item>
        <el-form-item label="负责人"><el-input v-model="form.leader" /></el-form-item>
        <el-form-item label="电话"><el-input v-model="form.phone" /></el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio :label="0">正常</el-radio>
            <el-radio :label="1">停用</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>
  </el-card>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox, type FormInstance, type FormRules } from 'element-plus'
import { getDeptTree, createDept, updateDept, deleteDept, type DeptTreeVO } from '@/api/dept'

const loading = ref(false)
const tableData = ref<DeptTreeVO[]>([])
const dialogVisible = ref(false)
const dialogTitle = ref('新增部门')
const formRef = ref<FormInstance>()
const form = reactive<Partial<DeptTreeVO>>({ parentId: 0, deptName: '', orderNum: 0, leader: '', phone: '', status: 0 })
const rules: FormRules = {
  parentId: [{ required: true, message: '请选择上级部门', trigger: 'change' }],
  deptName: [{ required: true, message: '请输入部门名称', trigger: 'blur' }]
}

const parentTree = computed(() => [{ id: 0, deptName: '顶级部门', parentId: -1, children: tableData.value }])

async function loadData() {
  loading.value = true
  try {
    const res = await getDeptTree()
    tableData.value = res.data
  } finally {
    loading.value = false
  }
}

function openDialog(row?: DeptTreeVO, isEdit = false, parentId?: number) {
  if (isEdit && row) {
    dialogTitle.value = '编辑部门'
    const { id, parentId, deptName, orderNum, leader, phone, status } = row
    Object.assign(form, { id, parentId, deptName, orderNum, leader, phone, status })
  } else {
    dialogTitle.value = '新增部门'
    Object.assign(form, { id: undefined, parentId: parentId ?? 0, deptName: '', orderNum: 0, leader: '', phone: '', status: 0 })
  }
  dialogVisible.value = true
}

async function handleSubmit() {
  await formRef.value?.validate()
  if (form.id) {
    await updateDept(form)
    ElMessage.success('修改成功')
  } else {
    await createDept(form)
    ElMessage.success('新增成功')
  }
  dialogVisible.value = false
  loadData()
}

async function handleDelete(id: number) {
  await ElMessageBox.confirm('确认删除该部门？', '提示', { type: 'warning' })
  await deleteDept(id)
  ElMessage.success('删除成功')
  loadData()
}

onMounted(loadData)
</script>