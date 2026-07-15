<template>
  <el-dialog :model-value="modelValue" width="1180px" top="4vh" destroy-on-close @close="emit('update:modelValue', false)">
    <template #header>
      <div class="detail-header">
        <div>
          <strong>{{ order?.order_no || '订单详情' }}</strong>
          <span class="muted"> / {{ order?.warehouse_no }}</span>
        </div>
        <div class="actions">
          <el-button v-if="canService" size="small" @click="openAction('inbound')">入库登记</el-button>
          <el-button v-if="canService || canInspection" size="small" @click="openAction('inspection')">检测结果</el-button>
          <el-button v-if="canService" size="small" @click="openAction('shipping')">发货登记</el-button>
          <el-button v-if="canService" size="small" @click="openAction('instruction')">客户指令</el-button>
          <el-button v-if="canService" size="small" type="warning" @click="openAction('exception')">异常</el-button>
        </div>
      </div>
    </template>

    <el-tabs v-model="activeTab">
      <el-tab-pane label="总览" name="overview">
        <div class="detail-grid">
          <Info label="客户名称" :value="order?.customer_name" />
          <Info label="芯片型号" :value="order?.chip_model" />
          <Info label="批次" :value="order?.batch_no" />
          <Info label="服务类型" :value="order?.service_type" />
          <Info label="应收 / 实收" :value="`${order?.expected_quantity || 0} / ${order?.received_quantity || 0}`" />
          <Info label="订单状态" :value="order?.status" />
          <Info label="风险等级" :value="order?.risk_level" />
          <Info label="仓位" :value="order?.warehouse_slot" />
          <Info label="备注" :value="order?.remark" />
        </div>
      </el-tab-pane>
      <el-tab-pane label="入库" name="inbound"><RecordTable :rows="detail?.inbounds" /></el-tab-pane>
      <el-tab-pane label="检测" name="inspection"><RecordTable :rows="detail?.inspections" /></el-tab-pane>
      <el-tab-pane label="发货" name="shipping"><RecordTable :rows="detail?.shippings" /></el-tab-pane>
      <el-tab-pane label="费用" name="fee">
        <el-button v-if="canService" class="tab-action" size="small" @click="openAction('fee')">新增费用</el-button>
        <RecordTable :rows="detail?.fees" />
      </el-tab-pane>
      <el-tab-pane label="客户指令" name="instruction"><RecordTable :rows="detail?.instructions" /></el-tab-pane>
      <el-tab-pane label="异常闭环" name="exception"><RecordTable :rows="detail?.exceptions" /></el-tab-pane>
      <el-tab-pane label="沟通记录" name="communication">
        <el-button class="tab-action" size="small" @click="openAction('communication')">新增沟通记录</el-button>
        <RecordTable :rows="detail?.communications" />
      </el-tab-pane>
      <el-tab-pane label="文件档案" name="file">
        <el-button v-if="canService || canInspection" class="tab-action" size="small" @click="openAction('file')">上传文件</el-button>
        <RecordTable :rows="detail?.files" />
      </el-tab-pane>
      <el-tab-pane label="操作日志" name="log"><RecordTable :rows="detail?.logs" /></el-tab-pane>
    </el-tabs>

    <WorkflowDialog v-model="workflowVisible" :type="workflowType" :order-id="orderId" @saved="refresh" />
  </el-dialog>
</template>

<script setup lang="ts">
import { computed, defineComponent, h, ref, watch } from 'vue'
import { downloadFile, getOrderDetail, previewFile } from '@/api/order'
import WorkflowDialog from './WorkflowDialog.vue'

const props = defineProps<{ modelValue: boolean; orderId: number | null }>()
const emit = defineEmits<{ 'update:modelValue': [value: boolean]; changed: [] }>()
const activeTab = ref('overview')
const detail = ref<any | null>(null)
const workflowVisible = ref(false)
const workflowType = ref('inbound')
const order = computed(() => detail.value?.order)
const roleCode = computed(() => localStorage.getItem('cxjc_role_code') || '')
const canService = computed(() => ['ADMIN', 'SERVICE'].includes(roleCode.value))
const canInspection = computed(() => roleCode.value === 'INSPECTION')

watch(
  () => [props.modelValue, props.orderId],
  () => {
    if (props.modelValue && props.orderId) {
      refresh()
    }
  },
  { immediate: true }
)

async function refresh() {
  if (!props.orderId) return
  detail.value = await getOrderDetail(props.orderId)
  emit('changed')
}

function openAction(type: string) {
  workflowType.value = type
  workflowVisible.value = true
}

const Info = defineComponent({
  props: { label: String, value: [String, Number] },
  setup(props) {
    return () => h('div', { class: 'detail-item' }, [
      h('div', { class: 'detail-label' }, props.label),
      h('div', { class: 'detail-value' }, String(props.value || '-'))
    ])
  }
})

const RecordTable = defineComponent({
  props: { rows: Array },
  setup(props) {
    return () => {
      const rows = (props.rows || []) as any[]
      if (!rows.length) return h('el-empty', { description: '暂无记录' })
      const keys = Object.keys(rows[0]).filter((key) => !['deleted'].includes(key))
      return h('el-table', { data: rows, border: true, height: 420 }, () =>
        keys.map((key) => {
          if (key === 'original_name') {
            return h('el-table-column', { prop: key, label: key, minWidth: 180 }, {
              default: ({ row }: any) => h('div', { class: 'file-actions' }, [
                h('el-button', {
                  text: true,
                  type: 'primary',
                  onClick: () => previewFile(row.id)
                }, () => row.original_name),
                h('el-button', {
                  text: true,
                  onClick: () => downloadFile(row.id, row.original_name)
                }, () => '下载')
              ])
            })
          }
          return h('el-table-column', { prop: key, label: key, minWidth: 130, showOverflowTooltip: true })
        })
      )
    }
  }
})
</script>

<style scoped>
.detail-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
}

.actions {
  display: flex;
  gap: 8px;
}

.tab-action {
  margin-bottom: 10px;
}

:deep(.file-actions) {
  display: flex;
  align-items: center;
  gap: 8px;
}
</style>
