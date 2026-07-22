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
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by)
SELECT o.id, 1000, 1000, '实收与订单一致。', 'HK-A01', CURRENT_TIMESTAMP, '初始演示数据补充入库流水。', 'service'
FROM biz_order o
WHERE o.order_no = 'CXJC20260714001'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '初始演示数据补充入库流水。');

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
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by)
SELECT o.id, 500, 480, '实收数量少 20pcs，需客户确认后再安排发货。', 'HK-B03', CURRENT_TIMESTAMP, '初始演示数据补充入库流水。', 'service'
FROM biz_order o
WHERE o.order_no = 'CXJC20260714002'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '初始演示数据补充入库流水。');

INSERT INTO sys_role (role_code, role_name, remark, sort_order)
SELECT 'ADMIN', '系统管理员', '系统配置、角色权限、审计日志管理', 1
WHERE NOT EXISTS (SELECT 1 FROM sys_role WHERE role_code = 'ADMIN');

INSERT INTO sys_role (role_code, role_name, remark, sort_order)
SELECT 'SERVICE', '我方客服', '订单全流程操作角色', 2
WHERE NOT EXISTS (SELECT 1 FROM sys_role WHERE role_code = 'SERVICE');

INSERT INTO sys_role (role_code, role_name, remark, sort_order)
SELECT 'HUATONG', '香港华通物流', '订单、文件、物流信息查看角色', 3
WHERE NOT EXISTS (SELECT 1 FROM sys_role WHERE role_code = 'HUATONG');

INSERT INTO sys_role (role_code, role_name, remark, sort_order)
SELECT 'INSPECTION', '深圳采芯检测', '检测结果录入和检测文件上传角色', 4
WHERE NOT EXISTS (SELECT 1 FROM sys_role WHERE role_code = 'INSPECTION');

INSERT INTO sys_permission (permission_code, permission_name, module_name, sort_order)
SELECT 'order:view', '查看订单', '订单管理', 1
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE permission_code = 'order:view');

INSERT INTO sys_permission (permission_code, permission_name, module_name, sort_order)
SELECT 'order:write', '新增编辑删除订单', '订单管理', 2
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE permission_code = 'order:write');

INSERT INTO sys_permission (permission_code, permission_name, module_name, sort_order)
SELECT 'inspection:write', '录入检测结果', '检测管理', 3
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE permission_code = 'inspection:write');

INSERT INTO sys_permission (permission_code, permission_name, module_name, sort_order)
SELECT 'file:upload', '上传文件', '文件档案', 4
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE permission_code = 'file:upload');

INSERT INTO sys_permission (permission_code, permission_name, module_name, sort_order)
SELECT 'file:download', '下载预览文件', '文件档案', 5
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE permission_code = 'file:download');

INSERT INTO sys_permission (permission_code, permission_name, module_name, sort_order)
SELECT 'system:manage', '系统配置管理', '系统管理', 6
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE permission_code = 'system:manage');

INSERT INTO sys_permission (permission_code, permission_name, module_name, sort_order)
SELECT 'audit:view', '查看审计日志', '审计日志', 7
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE permission_code = 'audit:view');

INSERT IGNORE INTO sys_role_permission (role_code, permission_code)
SELECT 'ADMIN', permission_code FROM sys_permission;

INSERT IGNORE INTO sys_role_permission (role_code, permission_code) VALUES
('SERVICE', 'order:view'),
('SERVICE', 'order:write'),
('SERVICE', 'file:upload'),
('SERVICE', 'file:download'),
('SERVICE', 'audit:view'),
('HUATONG', 'order:view'),
('HUATONG', 'file:upload'),
('HUATONG', 'file:download'),
('INSPECTION', 'order:view'),
('INSPECTION', 'inspection:write'),
('INSPECTION', 'file:upload'),
('INSPECTION', 'file:download');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '已录入', '已录入', 1, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '已录入');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '部分入库', '部分入库', 2, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '部分入库');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '已全部入库', '已全部入库', 3, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '已全部入库');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '检测中', '检测中', 4, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '检测中');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '检测完成', '检测完成', 5, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '检测完成');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '待发货', '待发货', 6, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '待发货');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '部分发货', '部分发货', 7, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '部分发货');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '已全部发货', '已全部发货', 8, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '已全部发货');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '已完成', '已完成', 9, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '已完成');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '异常处理中', '异常处理中', 10, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '异常处理中');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'order_status', '已取消', '已取消', 11, '订单状态'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'order_status' AND dict_value = '已取消');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'risk_level', '正常', '正常', 1, '风险等级'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'risk_level' AND dict_value = '正常');

INSERT INTO sys_dict (dict_type, dict_label, dict_value, sort_order, remark)
SELECT 'risk_level', '高风险', '高风险', 2, '风险等级'
WHERE NOT EXISTS (SELECT 1 FROM sys_dict WHERE dict_type = 'risk_level' AND dict_value = '高风险');

-- BEGIN PROTOTYPE_HTML_SEED_DATA
-- =====================================================================
-- prototype.html seed business data
-- Generated from prototype.html const seedOrders. Safe to execute repeatedly.
-- =====================================================================

-- HT-260629-018 / CX-20260629-018
INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, created_at, updated_at
)
SELECT
  'HT-260629-018', 'CX-20260629-018', '星河芯片贸易', 'H9HCNNNCPMMLXR', '2234', '代检 + 代发',
  7, 2, '检测中', 1, '到货差异 / 锁发货 / 检测异常 / 群聊异常',
  '中文 + 英文', 'HK-A3-12', 17, '系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。', 'service', 'service', '2026-07-06 14:20', '2026-07-06 14:20'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CX-20260629-018');
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by, created_at)
SELECT o.id, 7, 2, '系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。', 'HK-A3-12', '2026-07-06 14:20', '系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, '2234', '抽检 1 包', 0, 'PASS', 'PASS', '', '', '中文 + 英文', '标签与外观正常。', 'inspection', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = '2234');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, '2241', '抽检 1 包', 0, '待复核', 'PASS', '', '', '中文 + 英文', '标签印刷偏浅，等待客户确认。', 'inspection', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = '2241');
INSERT INTO biz_shipping (
  order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by, created_at
)
SELECT o.id, 0, '顺丰', '顺丰', NULL, '', '', '', '', '', 0, NULL, '系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_shipping x WHERE x.order_id = o.id AND x.shipping_method = '顺丰' AND IFNULL(x.tracking_no, '') = IFNULL(NULL, ''));
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '检测费', 3200, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '检测费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '物流费', 380, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '物流费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '仓储费', 420, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '仓储费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '滞仓费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '滞仓费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '其他服务费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '其他服务费');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '检测要求', '我方客服', '检测完成后先发报告，客户确认后再发货。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '检测完成后先发报告，客户确认后再发货。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '客户指令', '我方客服', '异常批次需同步客户确认，不可直接出货。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '异常批次需同步客户确认，不可直接出货。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '检测要求', '我方客服', '发货前必须补齐显微镜图和检测报告。', '按客户要求执行并回传结果', '待处理', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '发货前必须补齐显微镜图和检测报告。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '检测异常', '一般', '2241 批次外观待复核，等待客户判断是否继续发货。', '待确认', '我方客服', '', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '2241 批次外观待复核，等待客户判断是否继续发货。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '数量不符', '一般', '首批只到 2/7 件，剩余 5 件需要继续追踪。', '待确认', '我方客服', '', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '首批只到 2/7 件，剩余 5 件需要继续追踪。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '客户要求两个批次各抽检 1 包，检测完成后先发报告，确认后再发货，订单已标记“等通知发货”。', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '客户要求两个批次各抽检 1 包，检测完成后先发报告，确认后再发货，订单已标记“等通知发货”。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '首批已到仓 2 件，已补充外箱图和标签图，剩余 5 件待客户补货。', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '首批已到仓 2 件，已补充外箱图和标签图，剩余 5 件待客户补货。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '深圳检测', '2234 批次 PASS；2241 批次外观待复核，显微镜图已上传，请我方客服同步客户。', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '深圳检测' AND x.content = '2234 批次 PASS；2241 批次外观待复核，显微镜图已上传，请我方客服同步客户。');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '入库', '入库', '开箱照片-首批2件.jpg', 'prototype/HT-260629-018/开箱照片-首批2件.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = '开箱照片-首批2件.jpg');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '入库', '入库', '标签照片-2241.jpg', 'prototype/HT-260629-018/标签照片-2241.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = '标签照片-2241.jpg');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '检测', '检测', '2241-显微镜复核图.jpg', 'prototype/HT-260629-018/2241-显微镜复核图.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = '2241-显微镜复核图.jpg');
INSERT INTO biz_operation_log (order_id, action, content, operator, created_at)
SELECT o.id, '导入页面原型数据', '从 prototype.html 导入订单 HT-260629-018', 'system', '2026-07-06 14:20'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-018'
  AND NOT EXISTS (SELECT 1 FROM biz_operation_log x WHERE x.order_id = o.id AND x.action = '导入页面原型数据');

-- HT-260629-021 / CX-20260629-021
INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, created_at, updated_at
)
SELECT
  'HT-260629-021', 'CX-20260629-021', '启明电子', 'K4A8G085WC', '2310', '代发',
  3, 3, '已全部发货', 0, '正常',
  '无需报告', 'HK-B1-06', 4, '实收与订单一致。', 'service', 'service', '2026-07-05 17:45', '2026-07-05 17:45'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CX-20260629-021');
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by, created_at)
SELECT o.id, 3, 3, '实收与订单一致。', 'HK-B1-06', '2026-07-05 17:45', '实收与订单一致。', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '实收与订单一致。');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, '2310', '不检测', 0, '-', '-', '', '', '无需报告', '普通代发订单。', 'inspection', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = '2310');
INSERT INTO biz_shipping (
  order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by, created_at
)
SELECT o.id, 3, 'UPS', 'UPS', '1Z-900-CX21', '', '', '', '', '', 260, '2026-07-05 17:45', '实收与订单一致。', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_shipping x WHERE x.order_id = o.id AND x.shipping_method = 'UPS' AND IFNULL(x.tracking_no, '') = IFNULL('1Z-900-CX21', ''));
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '检测费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '检测费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '物流费', 260, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '物流费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '仓储费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '仓储费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '滞仓费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '滞仓费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '其他服务费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '其他服务费');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '客户指令', '我方客服', '普通代发订单，按客户确认渠道发出。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '普通代发订单，按客户确认渠道发出。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '发货方式', '我方客服', '发货后回传 UPS 面单和出货图。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '发货后回传 UPS 面单和出货图。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '客户确认直接 UPS 发出，无需检测。', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '客户确认直接 UPS 发出，无需检测。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', 'UPS 单号已归档，订单发货完成。', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = 'UPS 单号已归档，订单发货完成。');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '入库', '入库', '启明电子-入库单.pdf', 'prototype/HT-260629-021/启明电子-入库单.pdf', 'prototype', 0, 'application/pdf', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = '启明电子-入库单.pdf');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '发货', '发货', 'UPS面单-1Z-900-CX21.pdf', 'prototype/HT-260629-021/UPS面单-1Z-900-CX21.pdf', 'prototype', 0, 'application/pdf', 'service', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'UPS面单-1Z-900-CX21.pdf');
INSERT INTO biz_operation_log (order_id, action, content, operator, created_at)
SELECT o.id, '导入页面原型数据', '从 prototype.html 导入订单 HT-260629-021', 'system', '2026-07-05 17:45'
FROM biz_order o
WHERE o.order_no = 'CX-20260629-021'
  AND NOT EXISTS (SELECT 1 FROM biz_operation_log x WHERE x.order_id = o.id AND x.action = '导入页面原型数据');

-- HT-260628-009 / CX-20260628-009
INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, created_at, updated_at
)
SELECT
  'HT-260628-009', 'CX-20260628-009', '宏芯国际', 'MT41K512M16', '2407', '代存',
  5, 5, '已全部入库', 1, '锁发货 / 滞仓 / 群聊异常',
  '无需报告', 'HK-C2-09', 23, '实收与订单一致。', 'service', 'service', '2026-07-04 13:10', '2026-07-04 13:10'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CX-20260628-009');
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by, created_at)
SELECT o.id, 5, 5, '实收与订单一致。', 'HK-C2-09', '2026-07-04 13:10', '实收与订单一致。', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '实收与订单一致。');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, '2407', '不检测', 0, '-', '-', '', '', '无需报告', '客户要求暂存，等待发货通知。', 'inspection', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = '2407');
INSERT INTO biz_shipping (
  order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by, created_at
)
SELECT o.id, 0, '等通知', '等通知', NULL, '', '', '', '', '', 0, NULL, '实收与订单一致。', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_shipping x WHERE x.order_id = o.id AND x.shipping_method = '等通知' AND IFNULL(x.tracking_no, '') = IFNULL(NULL, ''));
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '检测费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '检测费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '物流费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '物流费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '仓储费', 520, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '仓储费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '滞仓费', 80, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '滞仓费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '其他服务费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '其他服务费');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '发货方式', '我方客服', '客户通知前暂存，不要发货。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '客户通知前暂存，不要发货。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '客户指令', '我方客服', '库龄超过 20 天需提醒客服确认是否继续仓储。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '库龄超过 20 天需提醒客服确认是否继续仓储。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '库龄预警', '一般', '库龄 23 天，已触发滞仓预警。', '待确认', '我方客服', '', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '库龄 23 天，已触发滞仓预警。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '客户通知先暂存，不要发货，已锁定发货状态。', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '客户通知先暂存，不要发货，已锁定发货状态。');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '入库', '入库', '宏芯国际-外箱图.jpg', 'prototype/HT-260628-009/宏芯国际-外箱图.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = '宏芯国际-外箱图.jpg');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '入库', '入库', '宏芯国际-入库单.pdf', 'prototype/HT-260628-009/宏芯国际-入库单.pdf', 'prototype', 0, 'application/pdf', 'service', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = '宏芯国际-入库单.pdf');
INSERT INTO biz_operation_log (order_id, action, content, operator, created_at)
SELECT o.id, '导入页面原型数据', '从 prototype.html 导入订单 HT-260628-009', 'system', '2026-07-04 13:10'
FROM biz_order o
WHERE o.order_no = 'CX-20260628-009'
  AND NOT EXISTS (SELECT 1 FROM biz_operation_log x WHERE x.order_id = o.id AND x.action = '导入页面原型数据');

-- X26061367 / CX-20260701-367
INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, created_at, updated_at
)
SELECT
  'X26061367', 'CX-20260701-367', '恒晟辉', 'STM6904TWEDS6F', 'X26061367', '代检 + 顺丰寄付',
  4000, 4000, '已全部发货', 0, '群聊异常',
  '中文', 'HK-SF-待发', 2, '华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。', 'service', 'service', '2026-07-08 09:25', '2026-07-08 09:25'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CX-20260701-367');
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by, created_at)
SELECT o.id, 4000, 4000, '华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。', 'HK-SF-待发', '2026-07-08 09:25', '华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, 'X26061367', '抽两片样品寄回深，样品标注型号和数量', 0, 'PASS', 'PASS', '', '', '中文', '两片样品需确认是否已取，需要尽快验完。', 'inspection', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = 'X26061367');
INSERT INTO biz_shipping (
  order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by, created_at
)
SELECT o.id, 4000, '顺丰寄付', '顺丰', '已换新顺丰运单号', '', '', '', '', '', 0, '2026-07-08 09:25', '华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_shipping x WHERE x.order_id = o.id AND x.shipping_method = '顺丰寄付' AND IFNULL(x.tracking_no, '') = IFNULL('已换新顺丰运单号', ''));
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '检测费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '检测费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '物流费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '物流费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '仓储费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '仓储费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '滞仓费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '滞仓费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '其他服务费', 300, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '其他服务费');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '检测要求', '我方客服', '检测后取两片样品寄回深圳，样品需标注型号和数量。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '检测后取两片样品寄回深圳，样品需标注型号和数量。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '单据资料', '我方客服', '需要打印一份入仓单 + INVOICE，使用指定收件资料。', '按客户要求执行并回传结果', '待处理', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '需要打印一份入仓单 + INVOICE，使用指定收件资料。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '发货方式', '我方客服', '二维码过不了机后改换顺丰码，新号码必须回传。', '按客户要求执行并回传结果', '待处理', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '二维码过不了机后改换顺丰码，新号码必须回传。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '二维码不过机', '一般', '顺丰二维码过不了机，已要求华通换新顺丰码。', '待确认', '我方客服', '', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '顺丰二维码过不了机，已要求华通换新顺丰码。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '额外费用待确认', '一般', 'SF 增加入仓服务费 HK$300，需要登记费用并确认是否可收。', '待确认', '我方客服', '', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = 'SF 增加入仓服务费 HK$300，需要登记费用并确认是否可收。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '检测异常', '一般', '两片样品是否已取需确认，需要尽快验完并闭环。', '待确认', '我方客服', '', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '两片样品是否已取需确认，需要尽快验完并闭环。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '检测完以后，取两片样品带回来，样品标注好型号、数量。这个验下。', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '检测完以后，取两片样品带回来，样品标注好型号、数量。这个验下。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '华通物流', '刚才 SF 打来说那个号码过不了机，是否再换个 SF 二维码？', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '华通物流' AND x.content = '刚才 SF 打来说那个号码过不了机，是否再换个 SF 二维码？');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '换吧，换了以后新的号码给我下。', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '换吧，换了以后新的号码给我下。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '华通物流', 'X26061367 已换顺丰运单号，并上传新标签照片。', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '华通物流' AND x.content = 'X26061367 已换顺丰运单号，并上传新标签照片。');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '入库', '入库', 'X26061367-本地到货照片.jpg', 'prototype/X26061367/X26061367-本地到货照片.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26061367-本地到货照片.jpg');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '发货', '发货', 'X26061367-新顺丰标签照片.jpg', 'prototype/X26061367/X26061367-新顺丰标签照片.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26061367-新顺丰标签照片.jpg');
INSERT INTO biz_operation_log (order_id, action, content, operator, created_at)
SELECT o.id, '导入页面原型数据', '从 prototype.html 导入订单 X26061367', 'system', '2026-07-08 09:25'
FROM biz_order o
WHERE o.order_no = 'CX-20260701-367'
  AND NOT EXISTS (SELECT 1 FROM biz_operation_log x WHERE x.order_id = o.id AND x.action = '导入页面原型数据');

-- X26071039 / CX-20260710-039
INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, created_at, updated_at
)
SELECT
  'X26071039', 'CX-20260710-039', '伯润万达', 'MT53E1G32D2FW-046 IT:C', 'X26071039-1', '代收 + 分货 + 顺丰寄付',
  999, 999, '已全部发货', 0, '群聊异常',
  '无需报告', 'HK-A-分货', 1, '客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。', 'service', 'service', '2026-07-07 16:41', '2026-07-07 16:41'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CX-20260710-039');
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by, created_at)
SELECT o.id, 999, 999, '客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。', 'HK-A-分货', '2026-07-07 16:41', '客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, 'X26071039-1', '240/250 片', 0, 'PASS', '-', '', '', '无需报告', '先把分好的 250 片剪 10 片下来，然后再发走。', 'inspection', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = 'X26071039-1');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, 'X26071039-2', '759 片', 0, 'PASS', '-', '', '', '无需报告', '减掉 240pcs 后剩余发出。', 'inspection', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = 'X26071039-2');
INSERT INTO biz_shipping (
  order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by, created_at
)
SELECT o.id, 999, '顺丰寄付', '顺丰', 'SF0210424898109 / SF0210424870616', '', '', '', '', '', 0, '2026-07-07 16:41', '客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_shipping x WHERE x.order_id = o.id AND x.shipping_method = '顺丰寄付' AND IFNULL(x.tracking_no, '') = IFNULL('SF0210424898109 / SF0210424870616', ''));
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '检测费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '检测费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '物流费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '物流费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '仓储费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '仓储费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '滞仓费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '滞仓费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '其他服务费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '其他服务费');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '分货留库', '我方客服', '分货：250pcs 与 759pcs 分开发。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '分货：250pcs 与 759pcs 分开发。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '分货留库', '我方客服', '先从 250 片中剪 10 片，再与另一批一起寄走。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '先从 250 片中剪 10 片，再与另一批一起寄走。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '发货方式', '我方客服', '每个拆分包裹必须分别回传顺丰单号和出货图。', '按客户要求执行并回传结果', '待处理', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '每个拆分包裹必须分别回传顺丰单号和出货图。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '检测异常', '一般', '分货数量需要人工复核，避免 250/759/999 口径不一致。', '待确认', '我方客服', '', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '分货数量需要人工复核，避免 250/759/999 口径不一致。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '一共 999pcs，减掉 240pcs，就是剩下 759pcs，把从 250 片里面剪下 10 片和这个装一起寄走。', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '一共 999pcs，减掉 240pcs，就是剩下 759pcs，把从 250 片里面剪下 10 片和这个装一起寄走。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '先把分好的那 250 片剪 10 片下来，然后再发走。', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '先把分好的那 250 片剪 10 片下来，然后再发走。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '华通物流', 'X26071039-1 出货图，X26071039-2 出货图。', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '华通物流' AND x.content = 'X26071039-1 出货图，X26071039-2 出货图。');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '发货', '发货', 'X26071039-1-出货图.jpg', 'prototype/X26071039/X26071039-1-出货图.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071039-1-出货图.jpg');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '发货', '发货', 'X26071039-2-出货图.jpg', 'prototype/X26071039/X26071039-2-出货图.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071039-2-出货图.jpg');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '发货', '发货', 'X26071039-顺丰寄付.pdf', 'prototype/X26071039/X26071039-顺丰寄付.pdf', 'prototype', 0, 'application/pdf', 'service', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071039-顺丰寄付.pdf');
INSERT INTO biz_operation_log (order_id, action, content, operator, created_at)
SELECT o.id, '导入页面原型数据', '从 prototype.html 导入订单 X26071039', 'system', '2026-07-07 16:41'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-039'
  AND NOT EXISTS (SELECT 1 FROM biz_operation_log x WHERE x.order_id = o.id AND x.action = '导入页面原型数据');

-- X26071044 / CX-20260710-044
INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, created_at, updated_at
)
SELECT
  'X26071044', 'CX-20260710-044', '凯新达', 'MT60B1G16HD-64B:H', 'X26071044', '代检',
  3000, 3000, '检测中', 1, '锁发货 / 检测异常 / 群聊异常',
  '英文', 'HK-检测待办', 1, '实收到货，客户要求香港外观、X-RAY、开盖、英文报告。', 'service', 'service', '2026-07-07 18:34', '2026-07-07 18:34'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CX-20260710-044');
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by, created_at)
SELECT o.id, 3000, 3000, '实收到货，客户要求香港外观、X-RAY、开盖、英文报告。', 'HK-检测待办', '2026-07-07 18:34', '实收到货，客户要求香港外观、X-RAY、开盖、英文报告。', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '实收到货，客户要求香港外观、X-RAY、开盖、英文报告。');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, 'X26071044', '申请编号 7506', 0, '待确认', '待确认', '', '', '英文', '香港外观、X-RAY、开盖、英文，申请编号 7506。', 'inspection', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = 'X26071044');
INSERT INTO biz_shipping (
  order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by, created_at
)
SELECT o.id, 0, '等通知', '等通知', NULL, '', '', '', '', '', 0, NULL, '实收到货，客户要求香港外观、X-RAY、开盖、英文报告。', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_shipping x WHERE x.order_id = o.id AND x.shipping_method = '等通知' AND IFNULL(x.tracking_no, '') = IFNULL(NULL, ''));
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '检测费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '检测费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '物流费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '物流费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '仓储费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '仓储费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '滞仓费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '滞仓费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '其他服务费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '其他服务费');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '检测要求', '我方客服', '检测项目：香港外观、X-RAY、开盖。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '检测项目：香港外观、X-RAY、开盖。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '检测要求', '我方客服', '报告语言：英文。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '报告语言：英文。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '检测要求', '我方客服', '申请编号：7506；检测任务需要尽快验完。', '按客户要求执行并回传结果', '待处理', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '申请编号：7506；检测任务需要尽快验完。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '检测异常', '一般', '两片样品未验完，需要当天闭环。', '待确认', '我方客服', '', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '两片样品未验完，需要当天闭环。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', 'X26071044 凯新达，香港外观、X-RAY、开盖、英文，申请编号 7506。', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = 'X26071044 凯新达，香港外观、X-RAY、开盖、英文，申请编号 7506。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '这个两片还没验，需要尽快验完。', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '这个两片还没验，需要尽快验完。');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '入库', '入库', 'X26071044-到货外箱图.jpg', 'prototype/X26071044/X26071044-到货外箱图.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071044-到货外箱图.jpg');
INSERT INTO biz_operation_log (order_id, action, content, operator, created_at)
SELECT o.id, '导入页面原型数据', '从 prototype.html 导入订单 X26071044', 'system', '2026-07-07 18:34'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-044'
  AND NOT EXISTS (SELECT 1 FROM biz_operation_log x WHERE x.order_id = o.id AND x.action = '导入页面原型数据');

-- X26071048 / CX-20260710-048
INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, created_at, updated_at
)
SELECT
  'X26071048', 'CX-20260710-048', '美创讯科', 'NT5AD512M16C4-HR', 'X26071048', '代收 + 包装处理',
  10000, 10000, '已全部入库', 1, '锁发货',
  '中文', 'HK-包装处理', 1, '客户要求换袋抽真空，原袋随货。', 'service', 'service', '2026-07-07 18:24', '2026-07-07 18:24'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CX-20260710-048');
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by, created_at)
SELECT o.id, 10000, 10000, '客户要求换袋抽真空，原袋随货。', 'HK-包装处理', '2026-07-07 18:24', '客户要求换袋抽真空，原袋随货。', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '客户要求换袋抽真空，原袋随货。');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, 'X26071048', '不抽检', 0, 'PASS', '-', '', '', '中文', '换袋抽真空，原袋随货。', 'inspection', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = 'X26071048');
INSERT INTO biz_shipping (
  order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by, created_at
)
SELECT o.id, 0, '等通知', '等通知', NULL, '', '', '', '', '', 0, NULL, '客户要求换袋抽真空，原袋随货。', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_shipping x WHERE x.order_id = o.id AND x.shipping_method = '等通知' AND IFNULL(x.tracking_no, '') = IFNULL(NULL, ''));
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '检测费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '检测费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '物流费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '物流费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '仓储费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '仓储费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '滞仓费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '滞仓费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '其他服务费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '其他服务费');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '包装要求', '我方客服', '包装要求：换袋抽真空，原袋随货。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '包装要求：换袋抽真空，原袋随货。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '包装要求', '我方客服', '处理完成后回传包装前后照片。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '处理完成后回传包装前后照片。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '换袋抽真空，原袋随货。', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '换袋抽真空，原袋随货。');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '入库', '入库', 'X26071048-外箱图.jpg', 'prototype/X26071048/X26071048-外箱图.jpg', 'prototype', 0, 'image/jpeg', 'service', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071048-外箱图.jpg');
INSERT INTO biz_operation_log (order_id, action, content, operator, created_at)
SELECT o.id, '导入页面原型数据', '从 prototype.html 导入订单 X26071048', 'system', '2026-07-07 18:24'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-048'
  AND NOT EXISTS (SELECT 1 FROM biz_operation_log x WHERE x.order_id = o.id AND x.action = '导入页面原型数据');

-- X26071005 / CX-20260710-005
INSERT INTO biz_order (
  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
  expected_quantity, received_quantity, status, shipping_locked, risk_level,
  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, created_at, updated_at
)
SELECT
  'X26071005', 'CX-20260710-005', '标签资料包客户', '标签 / INV / BPL / COC', 'X26071005', '代发 + 单据资料包',
  1, 1, '已全部入库', 1, '锁发货 / 检测异常 / 群聊异常',
  '无需报告', 'HK-文件待核', 0, '客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。', 'service', 'service', '2026-07-08 16:00', '2026-07-08 16:00'
WHERE NOT EXISTS (SELECT 1 FROM biz_order WHERE order_no = 'CX-20260710-005');
INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by, created_at)
SELECT o.id, 1, 1, '客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。', 'HK-文件待核', '2026-07-08 16:00', '客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_inbound x WHERE x.order_id = o.id AND x.remark = '客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。');
INSERT INTO biz_inspection (
  order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by, created_at
)
SELECT o.id, 'X26071005', '不检测', 0, '待确认', '-', '', '', '无需报告', '发货前需校验标签、品牌、INV/BPL、COC 和打印份数。', 'inspection', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_inspection x WHERE x.order_id = o.id AND x.batch_no = 'X26071005');
INSERT INTO biz_shipping (
  order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by, created_at
)
SELECT o.id, 0, '按文件安排', '待确认', NULL, '', '', '', '', '', 0, NULL, '客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_shipping x WHERE x.order_id = o.id AND x.shipping_method = '按文件安排' AND IFNULL(x.tracking_no, '') = IFNULL(NULL, ''));
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '检测费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '检测费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '物流费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '物流费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '仓储费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '仓储费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '滞仓费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '滞仓费');
INSERT INTO biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by, created_at)
SELECT o.id, '其他服务费', 0, 'HKD', 1, '页面原型导入费用', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_fee x WHERE x.order_id = o.id AND x.fee_type = '其他服务费');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '标签校验', '我方客服', '小标签贴内盘，大标签贴外箱；发货前回传标签照片。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '小标签贴内盘，大标签贴外箱；发货前回传标签照片。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '单据资料', '我方客服', '打印完整 INV/BPL 3 份、COC 1 份，按文件为准安排发货。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '打印完整 INV/BPL 3 份、COC 1 份，按文件为准安排发货。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '发货方式', '我方客服', '二维码下单不要填写发货描述，避免仓库/快递误按描述发错。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = '二维码下单不要填写发货描述，避免仓库/快递误按描述发错。');
INSERT INTO biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by, created_at)
SELECT o.id, '收件资料', '我方客服', 'FedEx 寄件信息需核对公司名、地址、联系人、电话和账号；字段有限制时拆分填写。', '按客户要求执行并回传结果', '已记录', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_instruction x WHERE x.order_id = o.id AND x.content = 'FedEx 寄件信息需核对公司名、地址、联系人、电话和账号；字段有限制时拆分填写。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '包装 / 标签异常', '一般', '标签内容不对且少一行，必须修正并回传照片后才能出货。', '待确认', '我方客服', '', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '标签内容不对且少一行，必须修正并回传照片后才能出货。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '重复 / 误发风险', '一般', '客户是否自己下单需要确认，避免重复发货或填错寄件方。', '待确认', '我方客服', '', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '客户是否自己下单需要确认，避免重复发货或填错寄件方。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '收件资料限制', '一般', '收件公司名字段有限制，不能同时填写两个公司名；需要确认地址拆分方式。', '待确认', '我方客服', '', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '收件公司名字段有限制，不能同时填写两个公司名；需要确认地址拆分方式。');
INSERT INTO biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by, created_at)
SELECT o.id, '签收单缺失', '一般', '签收单/派送回执需要确认是否已有，缺失时需追补。', '待确认', '我方客服', '', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_exception_task x WHERE x.order_id = o.id AND x.description = '签收单/派送回执需要确认是否已有，缺失时需追补。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '发货资料包已下发：标签、Invoice & Packing List、COC。需要打印完整 INV/BPL 3 份、COC 1 份，核对型号和 date。', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '发货资料包已下发：标签、Invoice & Packing List、COC。需要打印完整 INV/BPL 3 份、COC 1 份，核对型号和 date。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '华通物流', '反馈标签不对、少一行，已按文件修正并回传照片。', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '华通物流' AND x.content = '反馈标签不对、少一行，已按文件修正并回传照片。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', '以文件为准安排发出，二维码下单不要填写发货描述。', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = '以文件为准安排发出，二维码下单不要填写发货描述。');
INSERT INTO biz_communication (order_id, source_role, content, created_by, created_at)
SELECT o.id, '我方客服', 'FedEx 收件资料公司名字段有限制，超长内容拆到地址栏或备注，避免两个公司名同时填写。', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_communication x WHERE x.order_id = o.id AND x.source_role = '我方客服' AND x.content = 'FedEx 收件资料公司名字段有限制，超长内容拆到地址栏或备注，避免两个公司名同时填写。');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '单据', '单据', 'X26071005-标签.xls', 'prototype/X26071005/X26071005-标签.xls', 'prototype', 0, 'application/vnd.ms-excel', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071005-标签.xls');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '单据', '单据', 'X26071005-Invoice & List.xls', 'prototype/X26071005/X26071005-Invoice & List.xls', 'prototype', 0, 'application/vnd.ms-excel', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071005-Invoice & List.xls');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '单据', '单据', 'X26071005-COC.pdf', 'prototype/X26071005/X26071005-COC.pdf', 'prototype', 0, 'application/pdf', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071005-COC.pdf');
INSERT INTO biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by, uploaded_at)
SELECT o.id, '发货', '发货', 'X26071005-FedEx-Waybill.pdf', 'prototype/X26071005/X26071005-FedEx-Waybill.pdf', 'prototype', 0, 'application/pdf', 'service', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_file x WHERE x.order_id = o.id AND x.original_name = 'X26071005-FedEx-Waybill.pdf');
INSERT INTO biz_operation_log (order_id, action, content, operator, created_at)
SELECT o.id, '导入页面原型数据', '从 prototype.html 导入订单 X26071005', 'system', '2026-07-08 16:00'
FROM biz_order o
WHERE o.order_no = 'CX-20260710-005'
  AND NOT EXISTS (SELECT 1 FROM biz_operation_log x WHERE x.order_id = o.id AND x.action = '导入页面原型数据');

UPDATE biz_order o
LEFT JOIN (
  SELECT order_id, COALESCE(SUM(received_quantity), 0) AS total_inbound
  FROM biz_inbound
  GROUP BY order_id
) i ON i.order_id = o.id
LEFT JOIN (
  SELECT order_id, COALESCE(SUM(shipping_quantity), 0) AS total_shipped
  FROM biz_shipping
  GROUP BY order_id
) s ON s.order_id = o.id
SET
  o.received_quantity = COALESCE(i.total_inbound, o.received_quantity),
  o.shipped_quantity = COALESCE(s.total_shipped, 0);
-- END PROTOTYPE_HTML_SEED_DATA
