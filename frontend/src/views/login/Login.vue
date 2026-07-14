<template>
  <div class="login-page">
    <div class="login-box">
      <h1>采芯检测协同管理系统</h1>
      <el-form :model="form" label-position="top" @keyup.enter="submit">
        <el-form-item label="账号">
          <el-input v-model="form.username" size="large" autocomplete="username" />
        </el-form-item>
        <el-form-item label="密码">
          <el-input v-model="form.password" type="password" size="large" autocomplete="current-password" show-password />
        </el-form-item>
        <el-button type="primary" size="large" :loading="loading" class="login-button" @click="submit">
          登录
        </el-button>
      </el-form>
      <div class="hint">测试账号：service / 123456</div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { loginApi } from '@/api/auth'

const router = useRouter()
const loading = ref(false)
const form = reactive({
  username: 'service',
  password: '123456'
})

async function submit() {
  loading.value = true
  try {
    const data: any = await loginApi(form)
    localStorage.setItem('cxjc_token', data.token)
    localStorage.setItem('cxjc_user_name', data.user.real_name || data.user.REAL_NAME || form.username)
    localStorage.setItem('cxjc_role_code', data.user.role_code || data.user.ROLE_CODE || '')
    localStorage.setItem('cxjc_role_name', data.user.role_name || '')
    router.push('/orders')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-page {
  min-height: 100vh;
  display: grid;
  place-items: center;
  background: #edf2f8;
}

.login-box {
  width: 420px;
  padding: 32px;
  background: #fff;
  border: 1px solid #dfe6f2;
  border-radius: 8px;
}

h1 {
  margin: 0 0 26px;
  font-size: 24px;
  color: #172033;
}

.login-button {
  width: 100%;
}

.hint {
  margin-top: 14px;
  color: #667085;
  font-size: 13px;
}
</style>
