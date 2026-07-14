import axios from 'axios'
import { ElMessage } from 'element-plus'

const request = axios.create({
  baseURL: '/api',
  timeout: 15000
})

request.interceptors.request.use((config) => {
  const token = localStorage.getItem('cxjc_token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

request.interceptors.response.use(
  (response) => {
    const data = response.data
    if (data && data.code !== 0) {
      ElMessage.error(data.message || '接口请求失败')
      if (data.code === 401) {
        localStorage.removeItem('cxjc_token')
        window.location.href = '/login'
      }
      return Promise.reject(new Error(data.message || '接口请求失败'))
    }
    return data?.data
  },
  (error) => {
    const status = error.response?.status
    const message = error.response?.data?.message || error.message || '网络异常'
    ElMessage.error(message)
    if (status === 401) {
      localStorage.removeItem('cxjc_token')
      window.location.href = '/login'
    }
    return Promise.reject(error)
  }
)

export default request
