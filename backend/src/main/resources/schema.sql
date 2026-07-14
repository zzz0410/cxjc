CREATE TABLE IF NOT EXISTS sys_user (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(64) NOT NULL UNIQUE,
  password VARCHAR(128) NOT NULL,
  real_name VARCHAR(64) NOT NULL,
  role_code VARCHAR(32) NOT NULL,
  enabled TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS biz_order (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  warehouse_no VARCHAR(64) NOT NULL UNIQUE,
  order_no VARCHAR(64) NOT NULL UNIQUE,
  customer_name VARCHAR(128) NOT NULL,
  chip_model VARCHAR(128),
  batch_no VARCHAR(128),
  service_type VARCHAR(64),
  expected_quantity INT NOT NULL DEFAULT 0,
  received_quantity INT NOT NULL DEFAULT 0,
  status VARCHAR(32) NOT NULL DEFAULT '已录入',
  shipping_locked TINYINT NOT NULL DEFAULT 0,
  risk_level VARCHAR(32) NOT NULL DEFAULT '正常',
  report_language VARCHAR(32),
  warehouse_slot VARCHAR(64),
  storage_days INT NOT NULL DEFAULT 0,
  remark VARCHAR(1000),
  created_by VARCHAR(64),
  updated_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS biz_inbound (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  expected_quantity INT NOT NULL DEFAULT 0,
  received_quantity INT NOT NULL DEFAULT 0,
  difference_note VARCHAR(500),
  warehouse_slot VARCHAR(64),
  inbound_time TIMESTAMP,
  remark VARCHAR(1000),
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS biz_inspection (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  batch_no VARCHAR(128),
  inspection_items VARCHAR(500),
  sample_quantity INT NOT NULL DEFAULT 0,
  appearance_result VARCHAR(64),
  authenticity_result VARCHAR(64),
  xray_result VARCHAR(64),
  decap_result VARCHAR(64),
  report_language VARCHAR(32),
  conclusion VARCHAR(1000),
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS biz_shipping (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  shipping_method VARCHAR(64),
  carrier VARCHAR(64),
  tracking_no VARCHAR(128),
  courier_account VARCHAR(128),
  receiver_company VARCHAR(128),
  receiver_name VARCHAR(64),
  receiver_phone VARCHAR(64),
  receiver_address VARCHAR(500),
  freight_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  shipping_time TIMESTAMP,
  remark VARCHAR(1000),
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS biz_fee (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  fee_type VARCHAR(64) NOT NULL,
  amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  currency VARCHAR(16) NOT NULL DEFAULT 'CNY',
  confirmed TINYINT NOT NULL DEFAULT 0,
  remark VARCHAR(1000),
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS biz_instruction (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  instruction_type VARCHAR(64) NOT NULL,
  executor_role VARCHAR(64),
  content VARCHAR(1000) NOT NULL,
  acceptance_criteria VARCHAR(1000),
  status VARCHAR(32) NOT NULL DEFAULT '待处理',
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS biz_exception_task (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  exception_type VARCHAR(64) NOT NULL,
  level VARCHAR(32) NOT NULL DEFAULT '一般',
  description VARCHAR(1000) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT '待确认',
  owner VARCHAR(64),
  solution VARCHAR(1000),
  closed_at TIMESTAMP,
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS biz_communication (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  source_role VARCHAR(64) NOT NULL,
  content VARCHAR(1000) NOT NULL,
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS biz_file (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  biz_type VARCHAR(64) NOT NULL,
  file_type VARCHAR(64) NOT NULL,
  original_name VARCHAR(255) NOT NULL,
  storage_path VARCHAR(500) NOT NULL,
  file_size BIGINT NOT NULL DEFAULT 0,
  content_type VARCHAR(128),
  uploaded_by VARCHAR(64),
  uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS biz_operation_log (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT,
  action VARCHAR(64) NOT NULL,
  content VARCHAR(1000),
  operator VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
