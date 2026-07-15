<template>
  <div class="page">
    <div class="page-header">
      <h1 class="page-title">审计日志</h1>
    </div>
    <div class="panel">
      <el-tabs v-model="tab">
        <el-tab-pane label="操作日志" name="operation">
          <div class="toolbar">
            <div class="filter-row">
              <el-input v-model="operationQuery.keyword" clearable placeholder="动作或内容" style="width: 220px" />
              <el-input v-model="operationQuery.operator" clearable placeholder="操作人" style="width: 160px" />
              <el-button type="primary" @click="loadOperation">查询</el-button>
            </div>
          </div>
          <el-table :data="operationRows" border height="560">
            <el-table-column prop="id" label="ID" width="80" />
            <el-table-column prop="order_id" label="订单ID" width="100" />
            <el-table-column prop="action" label="动作" width="150" />
            <el-table-column prop="content" label="内容" show-overflow-tooltip />
            <el-table-column prop="operator" label="操作人" width="140" />
            <el-table-column prop="created_at" label="时间" width="180" />
          </el-table>
        </el-tab-pane>
        <el-tab-pane label="登录日志" name="login">
          <div class="toolbar">
            <div class="filter-row">
              <el-input v-model="loginQuery.username" clearable placeholder="账号" style="width: 180px" />
              <el-button type="primary" @click="loadLogin">查询</el-button>
            </div>
          </div>
          <el-table :data="loginRows" border height="560">
            <el-table-column prop="id" label="ID" width="80" />
            <el-table-column prop="username" label="账号" />
            <el-table-column prop="success" label="成功" width="90">
              <template #default="{ row }"><el-tag :type="row.success ? 'success' : 'danger'">{{ row.success ? '是' : '否' }}</el-tag></template>
            </el-table-column>
            <el-table-column prop="message" label="说明" />
            <el-table-column prop="login_at" label="时间" width="180" />
          </el-table>
        </el-tab-pane>
      </el-tabs>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref, watch } from 'vue'
import { listLoginLogs, listOperationLogs } from '@/api/audit'

const tab = ref('operation')
const operationRows = ref<any[]>([])
const loginRows = ref<any[]>([])
const operationQuery = reactive({ keyword: '', operator: '', page: 1, size: 50 })
const loginQuery = reactive({ username: '', page: 1, size: 50 })

async function loadOperation() {
  const data: any = await listOperationLogs(operationQuery)
  operationRows.value = data.records
}

async function loadLogin() {
  const data: any = await listLoginLogs(loginQuery)
  loginRows.value = data.records
}

watch(tab, () => {
  if (tab.value === 'login') loadLogin()
})

onMounted(loadOperation)
</script>
