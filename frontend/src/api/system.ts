import request from '@/utils/request'

export function listDicts(params: Record<string, unknown>) {
  return request.get('/system/dicts', { params })
}

export function createDict(data: Record<string, unknown>) {
  return request.post('/system/dicts', data)
}

export function updateDict(id: number, data: Record<string, unknown>) {
  return request.put(`/system/dicts/${id}`, data)
}

export function deleteDict(id: number) {
  return request.delete(`/system/dicts/${id}`)
}

export function listRoles() {
  return request.get('/system/roles')
}

export function listPermissions() {
  return request.get('/system/permissions')
}

export function getRolePermissions(roleCode: string) {
  return request.get(`/system/roles/${roleCode}/permissions`)
}

export function updateRolePermissions(roleCode: string, permissionCodes: string[]) {
  return request.put(`/system/roles/${roleCode}/permissions`, { permissionCodes })
}

export function listUsers() {
  return request.get('/system/users')
}

export function updateUserRole(id: number, roleCode: string) {
  return request.put(`/system/users/${id}/role`, { roleCode })
}
