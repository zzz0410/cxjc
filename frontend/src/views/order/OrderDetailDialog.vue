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
          <el-button v-if="canService" size="small" @click="openAction('photo')">拍照指令</el-button>
          <el-button v-if="canHuatong" size="small" @click="openAction('photo')">上传照片</el-button>
          <el-button v-if="canService" size="small" @click="openAction('instruction')">客户指令</el-button>
          <el-button v-if="canService" size="small" type="warning" @click="openAction('exception')">异常</el-button>
        </div>
      </div>
    </template>

    <el-tabs v-model="activeTab">
      <el-tab-pane label="总览" name="overview">
        <el-alert
          v-for="item in visiblePendingInstructions"
          :key="item.id"
          class="photo-alert"
          type="warning"
          :closable="false"
          :title="`${instructionName(item)}：${item.content || '-'}`"
          :description="`执行方：${item.executor_role || '-'}；验收标准：${item.acceptance_criteria || '-'}；状态：${item.status || '-'}`"
        />
        <div class="summary-strip">
          <div><span>订单数量</span><strong>{{ summary.expectedQuantity || 0 }}</strong></div>
          <div><span>累计入库</span><strong>{{ summary.totalInboundQuantity || 0 }}</strong></div>
          <div><span>累计发货</span><strong>{{ summary.totalShippedQuantity || 0 }}</strong></div>
          <div><span>剩余可发</span><strong>{{ summary.availableToShipQuantity || 0 }}</strong></div>
          <div><span>未入库</span><strong>{{ summary.unreceivedQuantity || 0 }}</strong></div>
        </div>
        <div class="detail-grid">
          <Info label="客户名称" :value="order?.customer_name" />
          <Info label="芯片型号" :value="order?.chip_model" />
          <Info label="批次" :value="order?.batch_no" />
          <Info label="服务类型" :value="order?.service_type" />
          <Info label="应收 / 实收 / 已发" :value="`${order?.expected_quantity || 0} / ${order?.received_quantity || 0} / ${order?.shipped_quantity || 0}`" />
          <Info label="订单状态" :value="order?.status" />
          <Info label="风险等级" :value="order?.risk_level" />
          <Info label="库位" :value="order?.warehouse_slot" />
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
        <el-button v-if="canHuatong" class="tab-action" size="small" @click="openAction('photo')">上传照片</el-button>
        <RecordTable :rows="detail?.files" />
      </el-tab-pane>
      <el-tab-pane label="操作日志" name="log"><RecordTable :rows="detail?.logs" /></el-tab-pane>
    </el-tabs>

    <WorkflowDialog
      v-model="workflowVisible"
      :type="workflowType"
      :order-id="orderId"
      :summary="summary"
      :photo-instructions="photoInstructions"
      @saved="refresh"
    />
    <el-dialog v-model="recordEditorVisible" :title="recordEditorTitle" width="720px" append-to-body>
      <el-form :model="recordForm" label-width="118px">
        <el-form-item v-for="field in editableFields" :key="field.key" :label="field.label">
          <el-input-number
            v-if="field.kind === 'number'"
            v-model="recordForm[field.key]"
            :min="0"
            style="width: 100%"
          />
          <el-switch v-else-if="field.kind === 'boolean'" v-model="recordForm[field.key]" />
          <el-input
            v-else
            v-model="recordForm[field.key]"
            :type="field.kind === 'textarea' ? 'textarea' : 'text'"
            :rows="field.kind === 'textarea' ? 3 : undefined"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="recordEditorVisible = false">取消</el-button>
        <el-button type="primary" @click="saveRecordEdit">保存</el-button>
      </template>
    </el-dialog>
  </el-dialog>
</template>

<script setup lang="ts">
import { computed, defineComponent, h, ref, resolveComponent, watch } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { deleteChildRecord, downloadFile, getOrderDetail, previewFile, updateChildRecord } from '@/api/order'
import WorkflowDialog from './WorkflowDialog.vue'

const props = defineProps<{ modelValue: boolean; orderId: number | null }>()
const emit = defineEmits<{ 'update:modelValue': [value: boolean]; changed: [] }>()
const activeTab = ref('overview')
const detail = ref<any | null>(null)
const workflowVisible = ref(false)
const workflowType = ref('inbound')
const recordEditorVisible = ref(false)
const editingRecord = ref<any | null>(null)
const editingRecordType = ref('')
const recordForm = ref<Record<string, any>>({})
const order = computed(() => detail.value?.order)
const summary = computed(() => detail.value?.summary || {})
const roleCode = computed(() => localStorage.getItem('cxjc_role_code') || '')
const canService = computed(() => ['ADMIN', 'SERVICE'].includes(roleCode.value))
const canInspection = computed(() => roleCode.value === 'INSPECTION')
const canHuatong = computed(() => roleCode.value === 'HUATONG')
const allInstructions = computed(() => detail.value?.instructions || [])
const photoInstructions = computed(() => allInstructions.value.filter((item: any) => isPhotoInstruction(item)))
const visiblePendingInstructions = computed(() =>
  allInstructions.value.filter((item: any) => {
    if (String(item.status || '') === '已上传照片') return false
    if (canHuatong.value) {
      return isHuatongInstruction(item) || isPhotoInstruction(item)
    }
    return isPhotoInstruction(item)
  })
)

const columnLabels: Record<string, string> = {
  id: 'ID',
  order_id: '订单ID',
  expected_quantity: '应到数量',
  received_quantity: '实收数量',
  shipping_quantity: '本次发货数量',
  difference_note: '差异说明',
  warehouse_slot: '库位',
  inbound_time: '入库时间',
  shipping_method: '发货方式',
  carrier: '物流渠道',
  tracking_no: '运单号',
  courier_account: '快递账号',
  receiver_company: '收件公司',
  receiver_name: '收件人',
  receiver_phone: '电话',
  receiver_address: '地址',
  freight_amount: '运费',
  shipping_time: '发货时间',
  batch_no: '批次',
  inspection_items: '检测项目',
  sample_quantity: '抽检数量',
  appearance_result: '外观判定',
  authenticity_result: '真伪判定',
  xray_result: 'X-RAY',
  decap_result: '开盖结果',
  report_language: '报告语言',
  conclusion: '结论',
  fee_type: '费用类型',
  amount: '金额',
  currency: '币种',
  confirmed: '已确认',
  instruction_type: '指令类型',
  executor_role: '执行方',
  content: '内容',
  acceptance_criteria: '验收标准',
  status: '状态',
  exception_type: '异常类型',
  level: '等级',
  owner: '负责人',
  description: '描述',
  solution: '处理方案',
  source_role: '来源角色',
  biz_type: '业务类型',
  file_type: '文件类型',
  original_name: '文件名',
  file_size: '文件大小',
  content_type: '文件类型',
  created_by: '创建人',
  created_at: '创建时间',
  uploaded_by: '上传人',
  uploaded_at: '上传时间',
  action: '操作',
  operator: '操作人',
  remark: '备注'
}

const recordEditorTitle = computed(() => `编辑${tabTitle(editingRecordType.value)}`)
const editableFields = computed(() => editableFieldMap[editingRecordType.value] || [])

const editableFieldMap: Record<string, Array<{ key: string; label: string; kind?: 'text' | 'textarea' | 'number' | 'boolean' }>> = {
  inbound: [
    { key: 'expected_quantity', label: '本次应到数量', kind: 'number' },
    { key: 'received_quantity', label: '本次实收数量', kind: 'number' },
    { key: 'warehouse_slot', label: '库位' },
    { key: 'difference_note', label: '差异说明', kind: 'textarea' },
    { key: 'remark', label: '备注', kind: 'textarea' }
  ],
  inspection: [
    { key: 'batch_no', label: '批次' },
    { key: 'inspection_items', label: '检测项目', kind: 'textarea' },
    { key: 'sample_quantity', label: '抽检数量', kind: 'number' },
    { key: 'appearance_result', label: '外观判定' },
    { key: 'authenticity_result', label: '真伪判定' },
    { key: 'xray_result', label: 'X-RAY' },
    { key: 'decap_result', label: '开盖结果' },
    { key: 'report_language', label: '报告语言' },
    { key: 'conclusion', label: '结论', kind: 'textarea' }
  ],
  shipping: [
    { key: 'shipping_quantity', label: '本次发货数量', kind: 'number' },
    { key: 'shipping_method', label: '发货方式' },
    { key: 'carrier', label: '物流渠道' },
    { key: 'tracking_no', label: '运单号' },
    { key: 'courier_account', label: '快递账号' },
    { key: 'receiver_company', label: '收件公司' },
    { key: 'receiver_name', label: '收件人' },
    { key: 'receiver_phone', label: '电话' },
    { key: 'receiver_address', label: '地址', kind: 'textarea' },
    { key: 'freight_amount', label: '运费', kind: 'number' },
    { key: 'remark', label: '备注', kind: 'textarea' }
  ],
  fee: [
    { key: 'fee_type', label: '费用类型' },
    { key: 'amount', label: '金额', kind: 'number' },
    { key: 'currency', label: '币种' },
    { key: 'confirmed', label: '已确认', kind: 'boolean' },
    { key: 'remark', label: '备注', kind: 'textarea' }
  ],
  instruction: [
    { key: 'instruction_type', label: '指令类型' },
    { key: 'executor_role', label: '执行方' },
    { key: 'content', label: '指令内容', kind: 'textarea' },
    { key: 'acceptance_criteria', label: '验收标准', kind: 'textarea' },
    { key: 'status', label: '状态' }
  ],
  exception: [
    { key: 'exception_type', label: '异常类型' },
    { key: 'level', label: '等级' },
    { key: 'owner', label: '负责人' },
    { key: 'description', label: '异常描述', kind: 'textarea' },
    { key: 'solution', label: '处理方案', kind: 'textarea' },
    { key: 'status', label: '状态' }
  ],
  communication: [
    { key: 'source_role', label: '来源角色' },
    { key: 'content', label: '沟通内容', kind: 'textarea' }
  ],
  file: [
    { key: 'biz_type', label: '业务类型' },
    { key: 'file_type', label: '文件类型' },
    { key: 'original_name', label: '文件名' }
  ]
}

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
  if (type === 'shipping' && Number(summary.value?.availableToShipQuantity || 0) <= 0) {
    ElMessage.warning('当前没有剩余可发数量，请先完成入库或检查已发数量')
    return
  }
  workflowType.value = type
  workflowVisible.value = true
}

function containsAny(value: unknown, words: string[]) {
  const text = String(value || '')
  return words.some((word) => text.includes(word))
}

function isPhotoInstruction(item: any) {
  return (
    item.instruction_type === 'PHOTO_REQUEST' ||
    containsAny(item.instruction_type, ['拍照', '照片'])
  )
}

function isHuatongInstruction(item: any) {
  return containsAny(item.executor_role, ['华通', '物流', 'HUATONG'])
}

function instructionName(item: any) {
  return isPhotoInstruction(item) ? '拍照要求' : (item.instruction_type || '客户指令')
}

function tabTitle(type: string) {
  const titles: Record<string, string> = {
    inbound: '入库记录',
    inspection: '检测记录',
    shipping: '发货记录',
    fee: '费用记录',
    instruction: '客户指令',
    exception: '异常记录',
    communication: '沟通记录',
    file: '文件档案'
  }
  return titles[type] || '业务记录'
}

function apiType(type: string) {
  const types: Record<string, string> = {
    inbound: 'inbound',
    inspection: 'inspections',
    shipping: 'shipping',
    fee: 'fees',
    instruction: 'instructions',
    exception: 'exceptions',
    communication: 'communications',
    file: 'files'
  }
  return types[type] || type
}

function canEditCurrentTab() {
  if (['overview', 'log'].includes(activeTab.value)) return false
  if (activeTab.value === 'file') return canService.value || canHuatong.value || canInspection.value
  if (activeTab.value === 'inspection') return canService.value || canInspection.value
  return canService.value
}

function openRecordEdit(row: any) {
  editingRecordType.value = activeTab.value
  editingRecord.value = row
  const form: Record<string, any> = {}
  for (const field of editableFieldMap[editingRecordType.value] || []) {
    if (field.kind === 'boolean') {
      form[field.key] = Boolean(row[field.key])
    } else {
      form[field.key] = row[field.key] ?? ''
    }
  }
  recordForm.value = form
  recordEditorVisible.value = true
}

async function saveRecordEdit() {
  if (!editingRecord.value) return
  await updateChildRecord(apiType(editingRecordType.value), editingRecord.value.id, recordForm.value)
  ElMessage.success('保存成功')
  recordEditorVisible.value = false
  await refresh()
}

async function deleteRecord(row: any) {
  await ElMessageBox.confirm(`确认删除这条${tabTitle(activeTab.value)}？`, '删除确认', { type: 'warning' })
  await deleteChildRecord(apiType(activeTab.value), row.id)
  ElMessage.success('已删除')
  await refresh()
}

async function closeException(row: any) {
  await updateChildRecord('exceptions', row.id, {
    exception_type: row.exception_type,
    level: row.level,
    owner: row.owner,
    description: row.description,
    solution: row.solution || '已处理完成',
    status: '已关闭'
  })
  ElMessage.success('异常已关闭')
  await refresh()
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
      const ElEmpty = resolveComponent('el-empty')
      const ElTable = resolveComponent('el-table')
      const ElTableColumn = resolveComponent('el-table-column')
      const ElButton = resolveComponent('el-button')
      if (!rows.length) return h(ElEmpty, { description: '暂无记录' })
      const keys = Object.keys(rows[0]).filter((key) => !['deleted', 'storage_path', 'storage_provider'].includes(key))
      return h(ElTable, { data: rows, border: true, height: 420 }, () =>
        [
        ...keys.map((key) => {
          if (key === 'original_name') {
            return h(ElTableColumn, { prop: key, label: columnLabels[key] || key, minWidth: 180 }, {
              default: ({ row }: any) => h('div', { class: 'file-actions' }, [
                h(ElButton, {
                  text: true,
                  type: 'primary',
                  onClick: () => previewFile(row.id)
                }, () => row.original_name),
                h(ElButton, {
                  text: true,
                  onClick: () => downloadFile(row.id, row.original_name)
                }, () => '下载')
              ])
            })
          }
          if (key === 'instruction_type') {
            return h(ElTableColumn, { prop: key, label: columnLabels[key] || key, minWidth: 130, showOverflowTooltip: true }, {
              default: ({ row }: any) => instructionName(row)
            })
          }
          return h(ElTableColumn, { prop: key, label: columnLabels[key] || key, minWidth: 130, showOverflowTooltip: true })
        }),
        canEditCurrentTab()
          ? h(ElTableColumn, { label: '操作', fixed: 'right', width: activeTab.value === 'exception' ? 190 : 130 }, {
              default: ({ row }: any) => h('div', { class: 'row-actions' }, [
                activeTab.value === 'exception' && String(row.status || '') !== '已关闭'
                  ? h(ElButton, { text: true, type: 'success', onClick: () => closeException(row) }, () => '关闭')
                  : null,
                h(ElButton, { text: true, type: 'primary', onClick: () => openRecordEdit(row) }, () => '编辑'),
                h(ElButton, { text: true, type: 'danger', onClick: () => deleteRecord(row) }, () => '删除')
              ])
            })
          : null
        ]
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

.summary-strip {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: 10px;
  margin-bottom: 14px;
}

.photo-alert {
  margin-bottom: 12px;
}

.summary-strip > div {
  border: 1px solid #e5eaf3;
  border-radius: 6px;
  padding: 10px 12px;
  background: #f8fafc;
}

.summary-strip span {
  display: block;
  color: #667085;
  font-size: 12px;
}

.summary-strip strong {
  display: block;
  margin-top: 4px;
  font-size: 20px;
  color: #172033;
}

.detail-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 12px;
}

:deep(.detail-item) {
  min-height: 64px;
  padding: 10px 12px;
  border: 1px solid #e5eaf3;
  border-radius: 6px;
  background: #fff;
}

:deep(.detail-label) {
  color: #667085;
  font-size: 12px;
}

:deep(.detail-value) {
  margin-top: 6px;
  color: #1f2937;
  word-break: break-word;
}

.tab-action {
  margin-bottom: 10px;
}

:deep(.file-actions) {
  display: flex;
  align-items: center;
  gap: 8px;
}

:deep(.row-actions) {
  display: flex;
  align-items: center;
  gap: 4px;
}
</style>
