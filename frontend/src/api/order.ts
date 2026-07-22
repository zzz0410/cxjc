import request from '@/utils/request'
import axios from 'axios'

export interface OrderQuery {
  keyword?: string
  status?: string
  riskLevel?: string
  page?: number
  size?: number
}

export interface OrderForm {
  id?: number
  warehouseNo: string
  orderNo: string
  customerName: string
  chipModel?: string
  batchNo?: string
  serviceType?: string
  expectedQuantity?: number
  status?: string
  shippingLocked?: boolean
  riskLevel?: string
  reportLanguage?: string
  warehouseSlot?: string
  storageDays?: number
  remark?: string
}

export function listOrders(params: OrderQuery) {
  return request.get('/orders', { params })
}

export function getOrderDetail(id: number) {
  return request.get(`/orders/${id}`)
}

export function createOrder(data: OrderForm) {
  return request.post('/orders', data)
}

export function updateOrder(id: number, data: OrderForm) {
  return request.put(`/orders/${id}`, data)
}

export function deleteOrder(id: number) {
  return request.delete(`/orders/${id}`)
}

export function lockOrder(id: number) {
  return request.post(`/orders/${id}/lock`)
}

export function unlockOrder(id: number) {
  return request.post(`/orders/${id}/unlock`)
}

export function addInbound(id: number, data: Record<string, unknown>) {
  return request.post(`/orders/${id}/inbound`, data)
}

export function addInspection(id: number, data: Record<string, unknown>) {
  return request.post(`/orders/${id}/inspections`, data)
}

export function addShipping(id: number, data: Record<string, unknown>) {
  return request.post(`/orders/${id}/shipping`, data)
}

export function addFee(id: number, data: Record<string, unknown>) {
  return request.post(`/orders/${id}/fees`, data)
}

export function addInstruction(id: number, data: Record<string, unknown>) {
  return request.post(`/orders/${id}/instructions`, data)
}

export function addException(id: number, data: Record<string, unknown>) {
  return request.post(`/orders/${id}/exceptions`, data)
}

export function addCommunication(id: number, data: Record<string, unknown>) {
  return request.post(`/orders/${id}/communications`, data)
}

export function addFileMeta(id: number, data: Record<string, unknown>) {
  return request.post(`/orders/${id}/files`, data)
}

export function updateChildRecord(type: string, id: number, data: Record<string, unknown>) {
  return request.put(`/${type}/${id}`, data)
}

export function deleteChildRecord(type: string, id: number) {
  return request.delete(`/${type}/${id}`)
}

export async function exportOrder(id: number) {
  const response = await axios.get(`/api/orders/${id}/export`, {
    responseType: 'blob',
    headers: authHeaders()
  })
  const disposition = response.headers['content-disposition'] || ''
  const matched = disposition.match(/filename\*=UTF-8''([^;]+)/)
  const fileName = matched ? decodeURIComponent(matched[1]) : `order-${id}.csv`
  downloadBlob(response.data, fileName)
}

export async function exportOrderExcel(id: number) {
  const response = await axios.get(`/api/orders/${id}/export/excel`, {
    responseType: 'blob',
    headers: authHeaders()
  })
  downloadBlob(response.data, fileNameFrom(response.headers['content-disposition'], `order-${id}.xlsx`))
}

export async function exportOrderPdf(id: number) {
  const response = await axios.get(`/api/orders/${id}/export/pdf`, {
    responseType: 'blob',
    headers: authHeaders()
  })
  downloadBlob(response.data, fileNameFrom(response.headers['content-disposition'], `order-${id}.pdf`))
}

export async function uploadOrderFile(id: number, data: { bizType: string; fileType: string; file: File }) {
  const form = new FormData()
  form.append('orderId', String(id))
  form.append('bizType', data.bizType)
  form.append('fileType', data.fileType)
  form.append('file', data.file)
  const response = await request.post('/files/upload', form, {
    headers: { 'Content-Type': 'multipart/form-data' }
  })
  return response
}

export async function downloadFile(id: number, name = `file-${id}`) {
  const response = await axios.get(`/api/files/${id}/download`, {
    responseType: 'blob',
    headers: authHeaders()
  })
  downloadBlob(response.data, name)
}

export async function previewFile(id: number) {
  const response = await axios.get(`/api/files/${id}/preview`, {
    responseType: 'blob',
    headers: authHeaders()
  })
  const url = URL.createObjectURL(response.data)
  window.open(url, '_blank')
  setTimeout(() => URL.revokeObjectURL(url), 60000)
}

function authHeaders() {
  const token = localStorage.getItem('cxjc_token')
  return token ? { Authorization: `Bearer ${token}` } : {}
}

function downloadBlob(blob: Blob, fileName: string) {
  const url = URL.createObjectURL(blob)
  const link = document.createElement('a')
  link.href = url
  link.download = fileName
  document.body.appendChild(link)
  link.click()
  link.remove()
  URL.revokeObjectURL(url)
}

function fileNameFrom(disposition: string, fallback: string) {
  const matched = disposition.match(/filename\*=UTF-8''([^;]+)/)
  return matched ? decodeURIComponent(matched[1]) : fallback
}
