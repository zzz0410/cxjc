<template>
  <div class="page">
    <div class="page-header">
      <h1 class="page-title">订单管理</h1>
      <div>
        <el-button :icon="Refresh" @click="loadOrders">刷新</el-button>
        <el-button v-if="canWrite" type="primary" :icon="Plus" @click="openCreate">新建订单</el-button>
      </div>
    </div>

    <div class="panel">
      <div class="toolbar">
        <div class="filter-row">
          <el-input v-model="query.keyword" clearable placeholder="搜索入仓号、订单编号、客户、型号、运单号" style="width: 380px" @keyup.enter="loadOrders" />
          <el-select v-model="query.status" clearable placeholder="订单状态" style="width: 150px">
            <el-option v-for="item in statusOptions" :key="item" :label="item" :value="item" />
          </el-select>
          <el-select v-model="query.riskLevel" clearable placeholder="风险等级" style="width: 130px">
            <el-option label="正常" value="正常" />
            <el-option label="关注" value="关注" />
            <el-option label="高风险" value="高风险" />
          </el-select>
          <el-button type="primary" :icon="Search" @click="loadOrders">查询</el-button>
        </div>
        <div class="muted">共 {{ total }} 单</div>
      </div>

      <el-table
        v-loading="loading"
        :data="orders"
        height="620"
        row-key="id"
        highlight-current-row
        @row-dblclick="openDetail"
      >
        <el-table-column prop="warehouse_no" label="入仓号" min-width="170" />
        <el-table-column prop="order_no" label="订单编号" min-width="160" />
        <el-table-column prop="customer_name" label="客户名称" min-width="130" />
        <el-table-column prop="chip_model" label="芯片型号" min-width="150" />
        <el-table-column prop="batch_no" label="批次" min-width="110" />
        <el-table-column prop="service_type" label="服务类型" min-width="150" />
        <el-table-column label="入库" width="120">
          <template #default="{ row }">{{ row.received_quantity || 0 }} / {{ row.expected_quantity || 0 }}</template>
        </el-table-column>
        <el-table-column label="发货" width="120">
          <template #default="{ row }">{{ row.shipped_quantity || 0 }} / {{ row.received_quantity || 0 }}</template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="120">
          <template #default="{ row }"><el-tag>{{ row.status }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="risk_level" label="风险" width="100">
          <template #default="{ row }">
            <el-tag :type="row.risk_level === '高风险' ? 'danger' : row.risk_level === '关注' ? 'warning' : 'success'">
              {{ row.risk_level }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="发货锁定" width="100">
          <template #default="{ row }">
            <el-tag v-if="row.shipping_locked" type="warning">等通知</el-tag>
            <span v-else class="muted">否</span>
          </template>
        </el-table-column>
        <el-table-column prop="updated_at" label="更新时间" min-width="170" />
        <el-table-column label="操作" fixed="right" width="300">
          <template #default="{ row }">
            <el-button text type="primary" @click="openDetail(row)">详情</el-button>
            <el-dropdown @command="(command: string) => downloadOrder(row, command)">
              <el-button text>导出</el-button>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item command="excel">Excel</el-dropdown-item>
                  <el-dropdown-item command="pdf">PDF</el-dropdown-item>
                  <el-dropdown-item command="csv">CSV</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
            <el-button v-if="canWrite" text @click="openEdit(row)">编辑</el-button>
            <el-button v-if="canWrite" text @click="toggleLock(row)">{{ row.shipping_locked ? '解除锁定' : '等通知' }}</el-button>
            <el-button v-if="canWrite" text type="danger" @click="remove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="query.page"
        v-model:page-size="query.size"
        class="pagination"
        background
        layout="total, sizes, prev, pager, next"
        :total="total"
        @change="loadOrders"
      />
    </div>

    <OrderFormDialog v-model="formVisible" :order="editingOrder" @saved="afterSaved" />
    <OrderDetailDialog v-model="detailVisible" :order-id="detailOrderId" @changed="afterSaved" />
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Refresh, Search } from '@element-plus/icons-vue'
import { deleteOrder, exportOrder, exportOrderExcel, exportOrderPdf, listOrders, lockOrder, unlockOrder } from '@/api/order'
import OrderFormDialog from './OrderFormDialog.vue'
import OrderDetailDialog from './OrderDetailDialog.vue'

const statusOptions = ['已录入', '部分入库', '已全部入库', '检测中', '检测完成', '待发货', '部分发货', '已全部发货', '已完成', '异常处理中', '已取消']
const loading = ref(false)
const orders = ref<any[]>([])
const total = ref(0)
const formVisible = ref(false)
const detailVisible = ref(false)
const editingOrder = ref<any | null>(null)
const detailOrderId = ref<number | null>(null)
const roleCode = computed(() => localStorage.getItem('cxjc_role_code') || '')
const canWrite = computed(() => ['ADMIN', 'SERVICE'].includes(roleCode.value))

const query = reactive({
  keyword: '',
  status: '',
  riskLevel: '',
  page: 1,
  size: 10
})

async function loadOrders() {
  loading.value = true
  try {
    const data: any = await listOrders(query)
    orders.value = data.records
    total.value = data.total
  } finally {
    loading.value = false
  }
}

function openCreate() {
  editingOrder.value = null
  formVisible.value = true
}

function openEdit(row: any) {
  editingOrder.value = row
  formVisible.value = true
}

function openDetail(row: any) {
  detailOrderId.value = row.id
  detailVisible.value = true
}

async function toggleLock(row: any) {
  if (row.shipping_locked) {
    await unlockOrder(row.id)
  } else {
    await lockOrder(row.id)
  }
  ElMessage.success('操作成功')
  loadOrders()
}

async function remove(row: any) {
  await ElMessageBox.confirm(`确认删除订单 ${row.order_no}？`, '删除确认', { type: 'warning' })
  await deleteOrder(row.id)
  ElMessage.success('已删除')
  loadOrders()
}

async function downloadOrder(row: any, type: string) {
  if (type === 'excel') {
    await exportOrderExcel(row.id)
    return
  }
  if (type === 'pdf') {
    await exportOrderPdf(row.id)
    return
  }
  await exportOrder(row.id)
}

function afterSaved() {
  loadOrders()
}

onMounted(loadOrders)
</script>

<style scoped>
.pagination {
  justify-content: flex-end;
  margin-top: 14px;
}
</style>
