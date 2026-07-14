import request from '@/utils/request'

export interface LoginPayload {
  username: string
  password: string
}

export function loginApi(data: LoginPayload) {
  return request.post('/auth/login', data)
}
