SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS sys_user (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(64) NOT NULL UNIQUE,
  password VARCHAR(128) NOT NULL,
  real_name VARCHAR(64) NOT NULL,
  role_code VARCHAR(32) NOT NULL,
  enabled TINYINT NOT NULL DEFAULT 1,
  last_login_at TIMESTAMP NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
  shipped_quantity INT NOT NULL DEFAULT 0,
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
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted TINYINT NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS biz_inbound (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  expected_quantity INT NOT NULL DEFAULT 0,
  received_quantity INT NOT NULL DEFAULT 0,
  difference_note VARCHAR(500),
  warehouse_slot VARCHAR(64),
  inbound_time TIMESTAMP NULL,
  remark VARCHAR(1000),
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS biz_shipping (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  shipping_quantity INT NOT NULL DEFAULT 0,
  shipping_method VARCHAR(64),
  carrier VARCHAR(64),
  tracking_no VARCHAR(128),
  courier_account VARCHAR(128),
  receiver_company VARCHAR(128),
  receiver_name VARCHAR(64),
  receiver_phone VARCHAR(64),
  receiver_address VARCHAR(500),
  freight_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  shipping_time TIMESTAMP NULL,
  remark VARCHAR(1000),
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS biz_exception_task (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  exception_type VARCHAR(64) NOT NULL,
  level VARCHAR(32) NOT NULL DEFAULT '一般',
  description VARCHAR(1000) NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT '待确认',
  owner VARCHAR(64),
  solution VARCHAR(1000),
  closed_at TIMESTAMP NULL,
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS biz_communication (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL,
  source_role VARCHAR(64) NOT NULL,
  content VARCHAR(1000) NOT NULL,
  created_by VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS biz_operation_log (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT,
  action VARCHAR(64) NOT NULL,
  content VARCHAR(1000),
  operator VARCHAR(64),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sys_login_log (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(64) NOT NULL,
  success TINYINT NOT NULL DEFAULT 0,
  message VARCHAR(255),
  login_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sys_role (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  role_code VARCHAR(32) NOT NULL UNIQUE,
  role_name VARCHAR(64) NOT NULL,
  remark VARCHAR(255),
  sort_order INT NOT NULL DEFAULT 0,
  enabled TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sys_permission (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  permission_code VARCHAR(128) NOT NULL UNIQUE,
  permission_name VARCHAR(128) NOT NULL,
  module_name VARCHAR(64) NOT NULL,
  remark VARCHAR(255),
  sort_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sys_role_permission (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  role_code VARCHAR(32) NOT NULL,
  permission_code VARCHAR(128) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uk_role_permission (role_code, permission_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS sys_dict (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  dict_type VARCHAR(64) NOT NULL,
  dict_label VARCHAR(128) NOT NULL,
  dict_value VARCHAR(128) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  enabled TINYINT NOT NULL DEFAULT 1,
  remark VARCHAR(255),
  deleted TINYINT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE sys_role MODIFY role_name VARCHAR(64) NOT NULL;
ALTER TABLE sys_role MODIFY remark VARCHAR(255);
ALTER TABLE sys_permission MODIFY permission_name VARCHAR(128) NOT NULL;
ALTER TABLE sys_permission MODIFY module_name VARCHAR(64) NOT NULL;
ALTER TABLE sys_dict MODIFY dict_label VARCHAR(128) NOT NULL;
ALTER TABLE sys_dict MODIFY dict_value VARCHAR(128) NOT NULL;

DROP PROCEDURE IF EXISTS add_column_if_not_exists;

DELIMITER $$

CREATE PROCEDURE add_column_if_not_exists(
  IN p_table_name VARCHAR(64),
  IN p_column_name VARCHAR(64),
  IN p_column_definition VARCHAR(500)
)
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = p_table_name
      AND column_name = p_column_name
  ) THEN
    SET @sql_text = CONCAT('ALTER TABLE `', p_table_name, '` ADD COLUMN `', p_column_name, '` ', p_column_definition);
    PREPARE stmt FROM @sql_text;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
  END IF;
END$$

DELIMITER ;

CALL add_column_if_not_exists('sys_user', 'last_login_at', 'TIMESTAMP NULL');
CALL add_column_if_not_exists('biz_file', 'storage_provider', 'VARCHAR(32) NOT NULL DEFAULT ''local'' AFTER storage_path');
CALL add_column_if_not_exists('biz_order', 'shipped_quantity', 'INT NOT NULL DEFAULT 0 AFTER received_quantity');
CALL add_column_if_not_exists('biz_shipping', 'shipping_quantity', 'INT NOT NULL DEFAULT 0 AFTER order_id');

DROP PROCEDURE IF EXISTS add_column_if_not_exists;

DROP PROCEDURE IF EXISTS add_index_if_not_exists;

DELIMITER $$

CREATE PROCEDURE add_index_if_not_exists(
  IN p_table_name VARCHAR(64),
  IN p_index_name VARCHAR(64),
  IN p_index_columns VARCHAR(500)
)
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.statistics
    WHERE table_schema = DATABASE()
      AND table_name = p_table_name
      AND index_name = p_index_name
  ) THEN
    SET @sql_text = CONCAT('ALTER TABLE `', p_table_name, '` ADD INDEX `', p_index_name, '` (', p_index_columns, ')');
    PREPARE stmt FROM @sql_text;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
  END IF;
END$$

DELIMITER ;

CALL add_index_if_not_exists('biz_order', 'idx_order_status', '`status`');
CALL add_index_if_not_exists('biz_order', 'idx_order_keyword', '`warehouse_no`, `order_no`, `customer_name`');
CALL add_index_if_not_exists('biz_inbound', 'idx_inbound_order', '`order_id`');
CALL add_index_if_not_exists('biz_inspection', 'idx_inspection_order', '`order_id`');
CALL add_index_if_not_exists('biz_shipping', 'idx_shipping_order', '`order_id`');
CALL add_index_if_not_exists('biz_shipping', 'idx_shipping_tracking_no', '`tracking_no`');
CALL add_index_if_not_exists('biz_fee', 'idx_fee_order', '`order_id`');
CALL add_index_if_not_exists('biz_instruction', 'idx_instruction_order', '`order_id`');
CALL add_index_if_not_exists('biz_exception_task', 'idx_exception_order', '`order_id`');
CALL add_index_if_not_exists('biz_communication', 'idx_communication_order', '`order_id`');
CALL add_index_if_not_exists('biz_file', 'idx_file_order', '`order_id`');
CALL add_index_if_not_exists('sys_login_log', 'idx_login_username', '`username`');
CALL add_index_if_not_exists('sys_login_log', 'idx_login_at', '`login_at`');
CALL add_index_if_not_exists('sys_dict', 'idx_dict_type', '`dict_type`, `deleted`');
CALL add_index_if_not_exists('sys_role_permission', 'idx_role_permission_role', '`role_code`');

DROP PROCEDURE IF EXISTS add_index_if_not_exists;
