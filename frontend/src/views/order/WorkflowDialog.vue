<template>
  <el-dialog :model-value="modelValue" :title="title" width="720px" append-to-body @close="emit('update:modelValue', false)">
    <el-form :model="form" label-width="116px">
      <template v-if="type === 'inbound'">
        <el-form-item label="本次应到数量"><el-input-number v-model="form.expectedQuantity" :min="0" style="width: 100%" /></el-form-item>
        <el-form-item label="本次实收数量" required><el-input-number v-model="form.receivedQuantity" :min="1" style="width: 100%" /></el-form-item>
        <el-form-item label="库位"><el-input v-model="form.warehouseSlot" /></el-form-item>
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
        <el-form-item label="报告语言"><el-input v-model="form.reportLanguage" /></el-form-item>
        <el-form-item label="结论"><el-input v-model="form.conclusion" type="textarea" /></el-form-item>
      </template>

      <template v-else-if="type === 'shipping'">
        <el-alert
          v-if="summary"
          class="quantity-alert"
          type="info"
          :closable="false"
          :title="`累计入库 ${summary.totalInboundQuantity || 0}，累计发货 ${summary.totalShippedQuantity || 0}，剩余可发 ${summary.availableToShipQuantity || 0}`"
        />
        <el-form-item label="本次发货数量" required>
          <el-input-number v-model="form.shippingQuantity" :min="1" :max="availableToShip || undefined" style="width: 100%" />
        </el-form-item>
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

      <template v-else-if="type === 'photo'">
        <template v-if="isHuatong">
          <el-alert class="quantity-alert" type="info" :closable="false" title="请按客户指令中的拍照要求上传照片，照片保存后可在文件档案中查看。" />
          <div v-if="photoInstructions.length" class="instruction-list">
            <div v-for="item in photoInstructions" :key="item.id" class="instruction-item">
              <strong>{{ item.status || '待处理' }}</strong>
              <span>{{ item.content || '-' }}</span>
              <small>验收标准：{{ item.acceptance_criteria || '-' }}</small>
            </div>
          </div>
        </template>
        <el-form-item label="拍照场景">
          <el-select v-model="form.photoScene" style="width: 100%">
            <el-option label="客户要求拍照" value="客户要求拍照" />
            <el-option label="入库照片" value="入库照片" />
            <el-option label="标签照片" value="标签照片" />
            <el-option label="包装照片" value="包装照片" />
            <el-option label="发货照片" value="发货照片" />
            <el-option label="异常照片" value="异常照片" />
          </el-select>
        </el-form-item>
        <template v-if="!isHuatong">
          <el-form-item label="执行方"><el-input v-model="form.executorRole" /></el-form-item>
          <el-form-item label="拍照要求" required><el-input v-model="form.content" type="textarea" :rows="3" /></el-form-item>
          <el-form-item label="验收标准"><el-input v-model="form.acceptanceCriteria" type="textarea" :rows="2" /></el-form-item>
        </template>
        <el-form-item v-else label="上传说明"><el-input v-model="form.remark" type="textarea" :rows="2" /></el-form-item>
        <el-form-item v-if="isHuatong" label="上传照片">
          <el-upload
            :auto-upload="false"
            :limit="20"
            multiple
            accept="image/*"
            :on-change="onFileChange"
            :on-remove="onFileRemove"
          >
            <el-button>选择照片</el-button>
          </el-upload>
        </el-form-item>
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

const props = defineProps<{
  modelValue: boolean
  type: string
  orderId: number | null
  summary?: Record<string, any> | null
  photoInstructions?: any[]
}>()
const emit = defineEmits<{ 'update:modelValue': [value: boolean]; saved: [] }>()
const saving = ref(false)
const selectedFile = ref<File | null>(null)
const selectedFiles = ref<File[]>([])
const form = reactive<Record<string, any>>({})
const summary = computed(() => props.summary)
const availableToShip = computed(() => Number(props.summary?.availableToShipQuantity || 0))
const roleCode = computed(() => localStorage.getItem('cxjc_role_code') || '')
const isHuatong = computed(() => roleCode.value === 'HUATONG')
const photoInstructions = computed(() => props.photoInstructions || [])

const title = computed(() => {
  const titleMap: Record<string, string> = {
    inbound: '入库登记',
    inspection: '录入检测结果',
    shipping: '发货登记',
    fee: '费用登记',
    instruction: '客户指令拆解',
    exception: '异常登记',
    communication: '新增沟通记录',
    photo: isHuatong.value ? '上传照片' : '拍照指令',
    file: '新增文件档案'
  }
  return titleMap[props.type] || '业务操作'
})

watch(
  () => [props.modelValue, props.type, props.summary?.availableToShipQuantity],
  () => {
    Object.keys(form).forEach((key) => delete form[key])
    selectedFile.value = null
    selectedFiles.value = []
    Object.assign(form, defaults(props.type))
  },
  { immediate: true }
)

function defaults(type: string) {
  const common = { operator: 'service' }
  if (type === 'inbound') return { ...common, expectedQuantity: 0, receivedQuantity: 1 }
  if (type === 'shipping') return { ...common, shippingQuantity: Math.max(availableToShip.value || 1, 1), freightAmount: 0 }
  if (type === 'fee') return { ...common, feeType: '其他服务费', currency: 'CNY', confirmed: false }
  if (type === 'instruction') return { ...common, instructionType: '检测要求', executorRole: '我方客服', status: '待处理' }
  if (type === 'exception') return { ...common, exceptionType: '客户资料缺失', level: '一般', status: '待确认' }
  if (type === 'communication') return { ...common, sourceRole: '我方客服' }
  if (type === 'photo') {
    return {
      ...common,
      photoScene: '客户要求拍照',
      executorRole: '华通物流',
      content: '客户要求拍照，照片上传后在文件档案中归档。',
      acceptanceCriteria: '按客户要求拍摄并上传清晰照片',
      status: '待处理',
      remark: '按客户拍照要求上传照片'
    }
  }
  if (type === 'file') return { ...common, bizType: '单据', fileType: '其他附件' }
  return common
}

function onFileChange(uploadFile: UploadFile) {
  selectedFile.value = uploadFile.raw || null
  if (props.type === 'photo' && uploadFile.raw && !selectedFiles.value.includes(uploadFile.raw)) {
    selectedFiles.value.push(uploadFile.raw)
  }
}

function onFileRemove(uploadFile?: UploadFile) {
  selectedFile.value = null
  if (props.type === 'photo' && uploadFile?.raw) {
    selectedFiles.value = selectedFiles.value.filter((file) => file !== uploadFile.raw)
  }
}

async function save() {
  if (!props.orderId) return
  if (props.type === 'shipping' && availableToShip.value <= 0) {
    ElMessage.error('当前没有剩余可发数量，请先完成入库')
    return
  }
  if (props.type === 'shipping' && Number(form.shippingQuantity || 0) > Number(props.summary?.availableToShipQuantity || 0)) {
    ElMessage.error('本次发货数量不能超过剩余可发数量')
    return
  }
  saving.value = true
  try {
    if (props.type === 'photo') {
      if (isHuatong.value) {
        if (!selectedFiles.value.length) {
          ElMessage.error('请选择要上传的照片')
          return
        }
        for (const file of selectedFiles.value) {
          await uploadOrderFile(props.orderId, {
            bizType: '照片',
            fileType: form.photoScene || '客户要求拍照',
            file
          })
        }
        await addCommunication(props.orderId, {
          sourceRole: '华通物流',
          content: `${form.photoScene || '客户要求拍照'}已上传${selectedFiles.value.length}张照片。${form.remark || ''}`
        })
      } else {
        if (!String(form.content || '').trim()) {
          ElMessage.error('请填写拍照要求')
          return
        }
        await addInstruction(props.orderId, {
          instructionType: 'PHOTO_REQUEST',
          executorRole: form.executorRole,
          content: form.content,
          acceptanceCriteria: form.acceptanceCriteria,
          status: form.status
        })
      }
    } else if (props.type === 'file') {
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

<style scoped>
.quantity-alert {
  margin-bottom: 14px;
}

.instruction-list {
  display: grid;
  gap: 8px;
  margin-bottom: 14px;
}

.instruction-item {
  display: grid;
  gap: 4px;
  padding: 10px 12px;
  border: 1px solid #e5eaf3;
  border-radius: 6px;
  background: #f8fafc;
}

.instruction-item strong {
  color: #c2410c;
}

.instruction-item small {
  color: #667085;
}
</style>
