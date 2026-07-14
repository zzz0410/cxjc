INSERT INTO sys_user (username, password, real_name, role_code)
SELECT 'admin', 'admin123', '系统管理员', 'ADMIN'
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username = 'admin');

INSERT INTO sys_user (username, password, real_name, role_code)
SELECT 'service', '123456', '我方客服', 'SERVICE'
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username = 'service');

INSERT INTO sys_user (username, password, real_name, role_code)
SELECT 'huatong', '123456', '香港华通物流', 'HUATONG'
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username = 'huatong');

INSERT INTO sys_user (username, password, real_name, role_code)
SELECT 'inspection', '123456', '深圳采芯检测', 'INSPECTION'
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE username = 'inspection');

INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by
)
SELECT
  'CX-HK-20260714-001', 'CXJC20260714001', '华通客户A', 'STM32F103C8T6', 'B2407-A',
  '外观+真伪+X-RAY', 1000, 1000, '待发货', 1, '正常', '中文', 'HK-A01', 2,
  '客户要求等通知发货，检测报告完成后统一归档。', 'service', 'service'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CXJC20260714001');

INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by
)
SELECT
  'CX-HK-20260714-002', 'CXJC20260714002', '华通客户B', 'ADUM1201ARZ', 'B2407-B',
  '入库+分货+发货', 500, 480, '异常处理中', 0, '高风险', '英文', 'HK-B03', 5,
  '实收数量少 20pcs，需客户确认后再安排发货。', 'service', 'service'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CXJC20260714002');
