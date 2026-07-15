import request from '@/utils/request'

export function listOperationLogs(params: Record<string, unknown>) {
  return request.get('/audit/operation-logs', { params })
}

export function listLoginLogs(params: Record<string, unknown>) {
  return request.get('/audit/login-logs', { params })
}
