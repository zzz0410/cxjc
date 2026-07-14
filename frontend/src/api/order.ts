import request from '@/utils/request'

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
  receivedQuantity?: number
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
