<template>
  <div class="page">
    <div class="page-header">
      <h1 class="page-title">字典配置</h1>
      <el-button type="primary" @click="openForm()">新增字典</el-button>
    </div>
    <div class="panel">
      <div class="toolbar">
        <div class="filter-row">
          <el-input v-model="query.type" clearable placeholder="字典类型" style="width: 180px" />
          <el-input v-model="query.keyword" clearable placeholder="标签或值" style="width: 220px" />
          <el-button type="primary" @click="load">查询</el-button>
        </div>
      </div>
      <el-table :data="rows" border>
        <el-table-column prop="dict_type" label="类型" />
        <el-table-column prop="dict_label" label="标签" />
        <el-table-column prop="dict_value" label="值" />
        <el-table-column prop="sort_order" label="排序" width="90" />
        <el-table-column prop="enabled" label="启用" width="90">
          <template #default="{ row }"><el-tag :type="row.enabled ? 'success' : 'info'">{{ row.enabled ? '是' : '否' }}</el-tag></template>
        </el-table-column>
        <el-table-column prop="remark" label="备注" />
        <el-table-column label="操作" width="140">
          <template #default="{ row }">
            <el-button text @click="openForm(row)">编辑</el-button>
            <el-button text type="danger" @click="remove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-pagination v-model:current-page="query.page" v-model:page-size="query.size" :total="total" layout="total, prev, pager, next" class="pagination" @change="load" />
    </div>

    <el-dialog v-model="visible" :title="form.id ? '编辑字典' : '新增字典'" width="560px">
      <el-form :model="form" label-width="90px">
        <el-form-item label="类型"><el-input v-model="form.dictType" /></el-form-item>
        <el-form-item label="标签"><el-input v-model="form.dictLabel" /></el-form-item>
        <el-form-item label="值"><el-input v-model="form.dictValue" /></el-form-item>
        <el-form-item label="排序"><el-input-number v-model="form.sortOrder" :min="0" /></el-form-item>
        <el-form-item label="启用"><el-switch v-model="form.enabled" /></el-form-item>
        <el-form-item label="备注"><el-input v-model="form.remark" type="textarea" /></el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="visible = false">取消</el-button>
        <el-button type="primary" @click="save">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { createDict, deleteDict, listDicts, updateDict } from '@/api/system'

const rows = ref<any[]>([])
const total = ref(0)
const visible = ref(false)
const query = reactive({ type: '', keyword: '', page: 1, size: 20 })
const form = reactive<any>({})

async function load() {
  const data: any = await listDicts(query)
  rows.value = data.records
  total.value = data.total
}

function openForm(row?: any) {
  Object.keys(form).forEach((key) => delete form[key])
  Object.assign(form, row ? {
    id: row.id,
    dictType: row.dict_type,
    dictLabel: row.dict_label,
    dictValue: row.dict_value,
    sortOrder: row.sort_order,
    enabled: Boolean(row.enabled),
    remark: row.remark
  } : { enabled: true, sortOrder: 0 })
  visible.value = true
}

async function save() {
  if (form.id) {
    await updateDict(form.id, form)
  } else {
    await createDict(form)
  }
  ElMessage.success('保存成功')
  visible.value = false
  load()
}

async function remove(row: any) {
  await ElMessageBox.confirm(`确认删除字典 ${row.dict_label}？`, '删除确认', { type: 'warning' })
  await deleteDict(row.id)
  ElMessage.success('已删除')
  load()
}

onMounted(load)
</script>

<style scoped>
.pagination {
  justify-content: flex-end;
  margin-top: 14px;
}
</style>
