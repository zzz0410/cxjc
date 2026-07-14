<template>
  <el-dialog :model-value="modelValue" :title="order ? '编辑订单' : '新建订单'" width="760px" @close="emit('update:modelValue', false)">
    <el-form :model="form" label-width="96px">
      <el-row :gutter="12">
        <el-col :span="12"><el-form-item label="入仓号"><el-input v-model="form.warehouseNo" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="订单编号"><el-input v-model="form.orderNo" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="客户名称"><el-input v-model="form.customerName" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="芯片型号"><el-input v-model="form.chipModel" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="批次"><el-input v-model="form.batchNo" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="服务类型"><el-input v-model="form.serviceType" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="应收数量"><el-input-number v-model="form.expectedQuantity" :min="0" style="width: 100%" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="实收数量"><el-input-number v-model="form.receivedQuantity" :min="0" style="width: 100%" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="订单状态"><el-select v-model="form.status" style="width: 100%"><el-option v-for="item in statusOptions" :key="item" :label="item" :value="item" /></el-select></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="风险等级"><el-select v-model="form.riskLevel" style="width: 100%"><el-option label="正常" value="正常" /><el-option label="关注" value="关注" /><el-option label="高风险" value="高风险" /></el-select></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="报告语言"><el-input v-model="form.reportLanguage" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="仓位"><el-input v-model="form.warehouseSlot" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="库龄"><el-input-number v-model="form.storageDays" :min="0" style="width: 100%" /></el-form-item></el-col>
        <el-col :span="12"><el-form-item label="等通知"><el-switch v-model="form.shippingLocked" /></el-form-item></el-col>
        <el-col :span="24"><el-form-item label="备注"><el-input v-model="form.remark" type="textarea" :rows="3" /></el-form-item></el-col>
      </el-row>
    </el-form>
    <template #footer>
      <el-button @click="emit('update:modelValue', false)">取消</el-button>
      <el-button type="primary" :loading="saving" @click="save">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { reactive, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { createOrder, updateOrder } from '@/api/order'
import { ref } from 'vue'

const props = defineProps<{ modelValue: boolean; order?: any | null }>()
const emit = defineEmits<{ 'update:modelValue': [value: boolean]; saved: [] }>()
const saving = ref(false)
const statusOptions = ['已录入', '已入库', '检测中', '检测完成', '待发货', '已发货', '已完结', '异常处理中', '已取消']
const form = reactive({
  warehouseNo: '',
  orderNo: '',
  customerName: '',
  chipModel: '',
  batchNo: '',
  serviceType: '',
  expectedQuantity: 0,
  receivedQuantity: 0,
  status: '已录入',
  shippingLocked: false,
  riskLevel: '正常',
  reportLanguage: '',
  warehouseSlot: '',
  storageDays: 0,
  remark: ''
})

watch(
  () => [props.modelValue, props.order],
  () => {
    const row = props.order || {}
    Object.assign(form, {
      warehouseNo: row.warehouse_no || '',
      orderNo: row.order_no || '',
      customerName: row.customer_name || '',
      chipModel: row.chip_model || '',
      batchNo: row.batch_no || '',
      serviceType: row.service_type || '',
      expectedQuantity: row.expected_quantity || 0,
      receivedQuantity: row.received_quantity || 0,
      status: row.status || '已录入',
      shippingLocked: Boolean(row.shipping_locked),
      riskLevel: row.risk_level || '正常',
      reportLanguage: row.report_language || '',
      warehouseSlot: row.warehouse_slot || '',
      storageDays: row.storage_days || 0,
      remark: row.remark || ''
    })
  },
  { immediate: true }
)

async function save() {
  saving.value = true
  try {
    if (props.order?.id) {
      await updateOrder(props.order.id, form)
    } else {
      await createOrder(form)
    }
    ElMessage.success('保存成功')
    emit('update:modelValue', false)
    emit('saved')
  } finally {
    saving.value = false
  }
}
</script>
