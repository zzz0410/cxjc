<template>
  <div class="page">
    <div class="page-header">
      <h1 class="page-title">角色权限</h1>
    </div>
    <div class="role-layout">
      <div class="panel role-list">
        <el-table :data="roles" highlight-current-row @row-click="selectRole">
          <el-table-column prop="role_name" label="角色" />
          <el-table-column prop="role_code" label="编码" />
        </el-table>
      </div>
      <div class="panel">
        <div class="permission-header">
          <strong>{{ currentRole?.role_name || '请选择角色' }}</strong>
          <el-button type="primary" :disabled="!currentRole" @click="save">保存权限</el-button>
        </div>
        <el-checkbox-group v-model="checked">
          <div class="permission-grid">
            <el-checkbox v-for="item in permissions" :key="item.permission_code" :label="item.permission_code" border>
              {{ item.module_name }} / {{ item.permission_name }}
            </el-checkbox>
          </div>
        </el-checkbox-group>
        <el-divider />
        <h3>用户角色</h3>
        <el-table :data="users" border>
          <el-table-column prop="username" label="账号" />
          <el-table-column prop="real_name" label="姓名" />
          <el-table-column label="角色">
            <template #default="{ row }">
              <el-select v-model="row.role_code" @change="(value: string) => changeUserRole(row, value)">
                <el-option v-for="role in roles" :key="role.role_code" :label="role.role_name" :value="role.role_code" />
              </el-select>
            </template>
          </el-table-column>
          <el-table-column prop="last_login_at" label="最后登录" />
        </el-table>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { getRolePermissions, listPermissions, listRoles, listUsers, updateRolePermissions, updateUserRole } from '@/api/system'

const roles = ref<any[]>([])
const permissions = ref<any[]>([])
const users = ref<any[]>([])
const currentRole = ref<any | null>(null)
const checked = ref<string[]>([])

async function load() {
  roles.value = await listRoles() as unknown as any[]
  permissions.value = await listPermissions() as unknown as any[]
  users.value = await listUsers() as unknown as any[]
}

async function selectRole(row: any) {
  currentRole.value = row
  checked.value = await getRolePermissions(row.role_code) as unknown as string[]
}

async function save() {
  if (!currentRole.value) return
  await updateRolePermissions(currentRole.value.role_code, checked.value)
  ElMessage.success('权限已保存')
}

async function changeUserRole(row: any, roleCode: string) {
  await updateUserRole(row.id, roleCode)
  ElMessage.success('用户角色已更新')
}

onMounted(load)
</script>

<style scoped>
.role-layout {
  display: grid;
  grid-template-columns: 360px 1fr;
  gap: 14px;
}

.permission-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 14px;
}

.permission-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 10px;
}
</style>
