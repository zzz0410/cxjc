<template>
  <el-container class="layout">
    <el-aside width="220px" class="aside">
      <div class="brand">
        <div class="brand-mark">CX</div>
        <div>
          <div class="brand-name">采芯检测</div>
          <div class="brand-sub">协同管理系统</div>
        </div>
      </div>
      <el-menu router default-active="/orders" class="menu">
        <el-menu-item index="/orders">
          <el-icon><Tickets /></el-icon>
          <span>订单管理</span>
        </el-menu-item>
        <el-menu-item v-if="canAudit" index="/audit/logs">
          <el-icon><DocumentChecked /></el-icon>
          <span>审计日志</span>
        </el-menu-item>
        <el-sub-menu v-if="isAdmin" index="/system">
          <template #title>
            <el-icon><Setting /></el-icon>
            <span>系统配置</span>
          </template>
          <el-menu-item index="/system/dicts">字典配置</el-menu-item>
          <el-menu-item index="/system/roles">角色权限</el-menu-item>
        </el-sub-menu>
      </el-menu>
    </el-aside>
    <el-container>
      <el-header class="header">
        <div>正式业务工作台</div>
        <div class="user">
          <span>{{ userName }}</span>
          <el-tag size="small">{{ roleName }}</el-tag>
          <el-button size="small" @click="logout">退出</el-button>
        </div>
      </el-header>
      <el-main class="main">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { DocumentChecked, Setting, Tickets } from '@element-plus/icons-vue'

const router = useRouter()
const userName = computed(() => localStorage.getItem('cxjc_user_name') || '我方客服')
const roleName = computed(() => localStorage.getItem('cxjc_role_name') || localStorage.getItem('cxjc_role_code') || '未识别角色')
const roleCode = computed(() => localStorage.getItem('cxjc_role_code') || '')
const isAdmin = computed(() => roleCode.value === 'ADMIN')
const canAudit = computed(() => ['ADMIN', 'SERVICE'].includes(roleCode.value))

function logout() {
  localStorage.removeItem('cxjc_token')
  localStorage.removeItem('cxjc_user_name')
  localStorage.removeItem('cxjc_role_code')
  localStorage.removeItem('cxjc_role_name')
  router.push('/login')
}
</script>

<style scoped>
.layout {
  min-height: 100vh;
}

.aside {
  background: #172033;
  color: #fff;
}

.brand {
  display: flex;
  gap: 12px;
  align-items: center;
  height: 64px;
  padding: 0 18px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.brand-mark {
  width: 36px;
  height: 36px;
  display: grid;
  place-items: center;
  border-radius: 8px;
  background: #ffffff;
  color: #172033;
  font-weight: 800;
}

.brand-name {
  font-size: 16px;
  font-weight: 700;
}

.brand-sub {
  color: #aab3c5;
  font-size: 12px;
  margin-top: 2px;
}

.menu {
  border-right: 0;
  background: transparent;
}

.menu :deep(.el-menu-item) {
  color: #d5dcea;
}

.menu :deep(.el-menu-item.is-active) {
  color: #fff;
  background: #2254a5;
}

.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 56px;
  background: #fff;
  border-bottom: 1px solid #e5eaf3;
}

.user {
  display: flex;
  gap: 12px;
  align-items: center;
}

.main {
  padding: 0;
}
</style>
