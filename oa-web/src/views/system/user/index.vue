<template>
  <el-card shadow="never">
    <el-form :inline="true" :model="query">
      <el-form-item label="用户名">
        <el-input v-model="query.username" placeholder="用户名" clearable />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" @click="loadData">查询</el-button>
        <el-button type="success" @click="openDialog()">新增</el-button>
      </el-form-item>
    </el-form>

    <el-table :data="tableData" v-loading="loading" border stripe>
      <el-table-column prop="username" label="用户名" width="120" />
      <el-table-column prop="nickname" label="昵称" width="120" />
      <el-table-column prop="deptName" label="部门" width="120" />
      <el-table-column prop="roleNames" label="角色">
        <template #default="{ row }">{{ (row.roleNames || []).join(', ') }}</template>
      </el-table-column>
      <el-table-column prop="status" label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'danger'">{{ row.status === 1 ? '正常' : '停用' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="220" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" @click="openDialog(row)">编辑</el-button>
          <el-button link type="warning" @click="openRoleDialog(row)">分配角色</el-button>
          <el-button link type="danger" @click="handleDelete(row.id)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <el-dialog v-model="dialogVisible" :title="form.id ? '编辑用户' : '新增用户'" width="500px">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="80px">
        <el-form-item label="用户名" prop="username">
          <el-input v-model="form.username" :disabled="!!form.id" />
        </el-form-item>
        <el-form-item label="密码" :prop="form.id ? '' : 'password'">
          <el-input v-model="form.password" type="password" :placeholder="form.id ? '留空则不修改' : '默认123456'" show-password />
        </el-form-item>
        <el-form-item label="昵称"><el-input v-model="form.nickname" /></el-form-item>
        <el-form-item label="部门" prop="deptId">
          <el-tree-select
              v-model="form.deptId"
              :data="deptTree"
              :props="{ label: 'deptName', value: 'id', children: 'children' }"
              check-strictly
              style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio :value="1">正常</el-radio>
            <el-radio :value="0">停用</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="roleDialogVisible" title="分配角色" width="400px">
      <el-checkbox-group v-model="selectedRoles">
        <el-checkbox v-for="r in roleList" :key="r.id" :label="r.id">{{ r.roleName }}</el-checkbox>
      </el-checkbox-group>
      <template #footer>
        <el-button @click="roleDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleAssignRoles">确定</el-button>
      </template>
    </el-dialog>
  </el-card>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox, type FormInstance, type FormRules } from 'element-plus'
import { listUsers, createUser, updateUser, deleteUser, assignRoles, type UserVO } from '@/api/user'
import { listRoles, type RoleVO } from '@/api/role'
import { getDeptTree, type DeptTreeVO } from '@/api/dept'

const loading = ref(false)
const tableData = ref<UserVO[]>([])
const deptTree = ref<DeptTreeVO[]>([])
const roleList = ref<RoleVO[]>([])
const query = reactive({ username: '' })

const dialogVisible = ref(false)
const roleDialogVisible = ref(false)
const formRef = ref<FormInstance>()
// 修复：默认状态改为 1（正常）
const form = reactive<UserVO>({ username: '', nickname: '', deptId: undefined, status: 1, password: '' })
const rules: FormRules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  deptId: [{ required: true, message: '请选择部门', trigger: 'change' }]
}
const selectedRoles = ref<number[]>([])
const currentUserId = ref(0)

async function loadData() {
  loading.value = true
  try {
    const res = await listUsers({ username: query.username || undefined })
    tableData.value = res.data || []
  } finally {
    loading.value = false
  }
}

// 修复：只取后端需要的字段，不包含 deptName
function openDialog(row?: UserVO) {
  if (row) {
    const { id, username, nickname, deptId, status, roleIds } = row
    Object.assign(form, { id, username, nickname, deptId, status, roleIds, password: '' })
  } else {
    Object.assign(form, { id: undefined, username: '', nickname: '', deptId: undefined, status: 1, password: '' })
  }
  dialogVisible.value = true
}

async function handleSubmit() {
  await formRef.value?.validate()
  if (form.id) {
    await updateUser(form)
    ElMessage.success('修改成功')
  } else {
    await createUser(form)
    ElMessage.success('新增成功')
  }
  dialogVisible.value = false
  loadData()
}

async function handleDelete(id?: number) {
  if (!id) return
  await ElMessageBox.confirm('确认删除该用户？', '提示', { type: 'warning' })
  await deleteUser(id)
  ElMessage.success('删除成功')
  loadData()
}

function openRoleDialog(row: UserVO) {
  currentUserId.value = row.id!
  selectedRoles.value = [...(row.roleIds || [])]
  roleDialogVisible.value = true
}

async function handleAssignRoles() {
  await assignRoles({ userId: currentUserId.value, roleIds: selectedRoles.value })
  ElMessage.success('分配成功')
  roleDialogVisible.value = false
  loadData()
}

onMounted(async () => {
  const [deptRes, roleRes] = await Promise.all([getDeptTree(), listRoles()])
  deptTree.value = deptRes.data
  roleList.value = roleRes.data
  loadData()
})
</script>