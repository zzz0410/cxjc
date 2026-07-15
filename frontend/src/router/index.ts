import { createRouter, createWebHistory } from 'vue-router'
import Login from '@/views/login/Login.vue'
import BasicLayout from '@/layouts/BasicLayout.vue'
import OrderList from '@/views/order/OrderList.vue'
import DictManage from '@/views/system/DictManage.vue'
import RoleManage from '@/views/system/RoleManage.vue'
import AuditLog from '@/views/audit/AuditLog.vue'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/login', component: Login },
    {
      path: '/',
      component: BasicLayout,
      children: [
        { path: '', redirect: '/orders' },
        { path: 'orders', component: OrderList },
        { path: 'system/dicts', component: DictManage },
        { path: 'system/roles', component: RoleManage },
        { path: 'audit/logs', component: AuditLog }
      ]
    }
  ]
})

router.beforeEach((to) => {
  const token = localStorage.getItem('cxjc_token')
  if (!token && to.path !== '/login') {
    return '/login'
  }
  if (token && to.path === '/login') {
    return '/orders'
  }
  return true
})

export default router
