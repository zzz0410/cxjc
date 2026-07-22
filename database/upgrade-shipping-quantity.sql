SET NAMES utf8mb4;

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

CALL add_index_if_not_exists('biz_shipping', 'idx_shipping_tracking_no', '`tracking_no`');

DROP PROCEDURE IF EXISTS add_index_if_not_exists;

INSERT INTO sys_role_permission (role_code, permission_code)
SELECT 'HUATONG', 'file:upload'
WHERE NOT EXISTS (
  SELECT 1
  FROM sys_role_permission
  WHERE role_code = 'HUATONG'
    AND permission_code = 'file:upload'
);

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

CALL add_column_if_not_exists('biz_order', 'shipped_quantity', 'INT NOT NULL DEFAULT 0 AFTER received_quantity');
CALL add_column_if_not_exists('biz_shipping', 'shipping_quantity', 'INT NOT NULL DEFAULT 0 AFTER order_id');

INSERT INTO biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by)
SELECT
  o.id,
  o.expected_quantity,
  o.received_quantity,
  '历史数据迁移自动生成入库流水',
  o.warehouse_slot,
  o.created_at,
  '历史数据迁移自动生成入库流水',
  'system'
FROM biz_order o
WHERE o.deleted = 0
  AND o.received_quantity > 0
  AND NOT EXISTS (SELECT 1 FROM biz_inbound i WHERE i.order_id = o.id);

UPDATE biz_shipping s
JOIN biz_order o ON o.id = s.order_id
JOIN (
  SELECT order_id, COUNT(*) AS shipping_count
  FROM biz_shipping
  GROUP BY order_id
) c ON c.order_id = s.order_id
SET s.shipping_quantity = o.received_quantity
WHERE s.shipping_quantity = 0
  AND o.received_quantity > 0
  AND c.shipping_count = 1
  AND (
    o.status IN ('已发货', '已全部发货', '已完成')
    OR (s.shipping_time IS NOT NULL AND IFNULL(s.tracking_no, '') <> '')
  );

UPDATE biz_order
SET status = CASE
  WHEN status = '已入库' THEN '已全部入库'
  WHEN status = '已发货' THEN '已全部发货'
  ELSE status
END
WHERE status IN ('已入库', '已发货');

UPDATE biz_order o
LEFT JOIN (
  SELECT order_id, COALESCE(SUM(received_quantity), 0) AS total_inbound
  FROM biz_inbound
  GROUP BY order_id
) i ON i.order_id = o.id
SET o.received_quantity = COALESCE(i.total_inbound, o.received_quantity);

UPDATE biz_order o
LEFT JOIN (
  SELECT order_id, COALESCE(SUM(shipping_quantity), 0) AS total_shipped
  FROM biz_shipping
  GROUP BY order_id
) s ON s.order_id = o.id
SET o.shipped_quantity = COALESCE(s.total_shipped, 0);

DROP PROCEDURE IF EXISTS add_column_if_not_exists;
