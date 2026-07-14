<template>
  <el-dialog :model-value="modelValue" :title="title" width="720px" append-to-body @close="emit('update:modelValue', false)">
    <el-form :model="form" label-width="112px">
      <template v-if="type === 'inbound'">
        <el-form-item label="应到数量"><el-input-number v-model="form.expectedQuantity" :min="0" style="width: 100%" /></el-form-item>
        <el-form-item label="实收数量"><el-input-number v-model="form.receivedQuantity" :min="0" style="width: 100%" /></el-form-item>
        <el-form-item label="仓位"><el-input v-model="form.warehouseSlot" /></el-form-item>
        <el-form-item label="差异说明"><el-input v-model="form.differenceNote" type="textarea" /></el-form-item>
      </template>
      <template v-else-if="type === 'inspection'">
        <el-form-item label="批次"><el-input v-model="form.batchNo" /></el-form-item>
        <el-form-item label="检测项目"><el-input v-model="form.inspectionItems" /></el-form-item>
        <el-form-item label="抽检数量"><el-input-number v-model="form.sampleQuantity" :min="0" style="width: 100%" /></el-form-item>
        <el-form-item label="外观判定"><el-input v-model="form.appearanceResult" /></el-form-item>
        <el-form-item label="真伪判定"><el-input v-model="form.authenticityResult" /></el-form-item>
        <el-form-item label="X-RAY"><el-input v-model="form.xrayResult" /></el-form-item>
        <el-form-item label="开盖结果"><el-input v-model="form.decapResult" /></el-form-item>
        <el-form-item label="结论"><el-input v-model="form.conclusion" type="textarea" /></el-form-item>
      </template>
      <template v-else-if="type === 'shipping'">
        <el-form-item label="发货方式"><el-input v-model="form.shippingMethod" /></el-form-item>
        <el-form-item label="物流渠道"><el-input v-model="form.carrier" /></el-form-item>
        <el-form-item label="运单号"><el-input v-model="form.trackingNo" /></el-form-item>
        <el-form-item label="快递账号"><el-input v-model="form.courierAccount" /></el-form-item>
        <el-form-item label="收件公司"><el-input v-model="form.receiverCompany" /></el-form-item>
        <el-form-item label="收件人"><el-input v-model="form.receiverName" /></el-form-item>
        <el-form-item label="电话"><el-input v-model="form.receiverPhone" /></el-form-item>
        <el-form-item label="地址"><el-input v-model="form.receiverAddress" type="textarea" /></el-form-item>
        <el-form-item label="运费"><el-input-number v-model="form.freightAmount" :min="0" style="width: 100%" /></el-form-item>
      </template>
      <template v-else-if="type === 'fee'">
        <el-form-item label="费用类型"><el-input v-model="form.feeType" /></el-form-item>
        <el-form-item label="金额"><el-input-number v-model="form.amount" :min="0" style="width: 100%" /></el-form-item>
        <el-form-item label="币种"><el-input v-model="form.currency" /></el-form-item>
        <el-form-item label="已确认"><el-switch v-model="form.confirmed" /></el-form-item>
      </template>
      <template v-else-if="type === 'instruction'">
        <el-form-item label="指令类型"><el-input v-model="form.instructionType" /></el-form-item>
        <el-form-item label="执行方"><el-input v-model="form.executorRole" /></el-form-item>
        <el-form-item label="指令内容"><el-input v-model="form.content" type="textarea" /></el-form-item>
        <el-form-item label="验收标准"><el-input v-model="form.acceptanceCriteria" type="textarea" /></el-form-item>
        <el-form-item label="状态"><el-input v-model="form.status" /></el-form-item>
      </template>
      <template v-else-if="type === 'exception'">
        <el-form-item label="异常类型"><el-input v-model="form.exceptionType" /></el-form-item>
        <el-form-item label="等级"><el-input v-model="form.level" /></el-form-item>
        <el-form-item label="负责人"><el-input v-model="form.owner" /></el-form-item>
        <el-form-item label="异常描述"><el-input v-model="form.description" type="textarea" /></el-form-item>
        <el-form-item label="处理方案"><el-input v-model="form.solution" type="textarea" /></el-form-item>
      </template>
      <template v-else-if="type === 'communication'">
        <el-form-item label="来源角色"><el-input v-model="form.sourceRole" /></el-form-item>
        <el-form-item label="沟通内容"><el-input v-model="form.content" type="textarea" /></el-form-item>
      </template>
      <template v-else-if="type === 'file'">
        <el-form-item label="业务类型"><el-input v-model="form.bizType" /></el-form-item>
        <el-form-item label="文件类型"><el-input v-model="form.fileType" /></el-form-item>
        <el-form-item label="选择文件">
          <el-upload :auto-upload="false" :limit="1" :on-change="onFileChange" :on-remove="onFileRemove">
            <el-button>选择文件</el-button>
          </el-upload>
        </el-form-item>
      </template>
      <el-form-item label="备注" v-if="['inbound', 'shipping', 'fee'].includes(type)">
        <el-input v-model="form.remark" type="textarea" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="emit('update:modelValue', false)">取消</el-button>
      <el-button type="primary" :loading="saving" @click="save">保存</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { computed, reactive, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import { addCommunication, addException, addFee, addInbound, addInspection, addInstruction, addShipping, uploadOrderFile } from '@/api/order'
import type { UploadFile } from 'element-plus'

const props = defineProps<{ modelValue: boolean; type: string; orderId: number | null }>()
const emit = defineEmits<{ 'update:modelValue': [value: boolean]; saved: [] }>()
const saving = ref(false)
const selectedFile = ref<File | null>(null)
const form = reactive<Record<string, any>>({})
const titleMap: Record<string, string> = {
  inbound: '入库登记',
  inspection: '录入检测结果',
  shipping: '发货登记',
  fee: '费用登记',
  instruction: '客户指令拆解',
  exception: '异常登记',
  communication: '新增沟通记录',
  file: '新增文件档案'
}
const title = computed(() => titleMap[props.type] || '业务操作')

watch(
  () => [props.modelValue, props.type],
  () => {
    Object.keys(form).forEach((key) => delete form[key])
    selectedFile.value = null
    Object.assign(form, defaults(props.type))
  },
  { immediate: true }
)

function defaults(type: string) {
  const common = { operator: 'service' }
  if (type === 'fee') return { ...common, feeType: '其他服务费', currency: 'CNY', confirmed: false }
  if (type === 'instruction') return { ...common, instructionType: '检测要求', executorRole: '我方客服', status: '待处理' }
  if (type === 'exception') return { ...common, exceptionType: '客户资料缺失', level: '一般', status: '待确认' }
  if (type === 'communication') return { ...common, sourceRole: '我方客服' }
  if (type === 'file') return { ...common, bizType: '单据', fileType: '其他附件' }
  return common
}

function onFileChange(uploadFile: UploadFile) {
  selectedFile.value = uploadFile.raw || null
}

function onFileRemove() {
  selectedFile.value = null
}

async function save() {
  if (!props.orderId) return
  saving.value = true
  try {
    if (props.type === 'file') {
      if (!selectedFile.value) {
        ElMessage.error('请选择要上传的文件')
        return
      }
      await uploadOrderFile(props.orderId, {
        bizType: form.bizType,
        fileType: form.fileType,
        file: selectedFile.value
      })
    } else {
      const handlers: Record<string, Function> = {
      inbound: addInbound,
      inspection: addInspection,
      shipping: addShipping,
      fee: addFee,
      instruction: addInstruction,
      exception: addException,
      communication: addCommunication
      }
      await handlers[props.type](props.orderId, form)
    }
    ElMessage.success('保存成功')
    emit('update:modelValue', false)
    emit('saved')
  } finally {
    saving.value = false
  }
}
</script>
