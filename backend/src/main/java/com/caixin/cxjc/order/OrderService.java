package com.caixin.cxjc.order;

import com.caixin.cxjc.common.PageResult;
import com.caixin.cxjc.security.CurrentUserHolder;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.StringJoiner;

@Service
public class OrderService {
    private final JdbcTemplate jdbcTemplate;

    public OrderService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public PageResult<Map<String, Object>> list(String keyword, String status, String riskLevel, int page, int size) {
        List<Object> params = new ArrayList<>();
        String where = buildWhere(keyword, status, riskLevel, params);
        long total = jdbcTemplate.queryForObject("select count(*) from biz_order " + where, Long.class, params.toArray());
        params.add(size);
        params.add((page - 1) * size);
        List<Map<String, Object>> records = jdbcTemplate.queryForList(
            "select * from biz_order " + where + " order by updated_at desc, id desc limit ? offset ?",
            params.toArray()
        );
        return new PageResult<>(records, total, page, size);
    }

    @Transactional
    public Map<String, Object> create(Map<String, Object> body) {
        String orderNo = defaultText(body, "orderNo", "CXJC" + System.currentTimeMillis());
        String warehouseNo = defaultText(body, "warehouseNo", "CX-HK-" + System.currentTimeMillis());
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement ps = connection.prepareStatement("""
                insert into biz_order (
                  warehouse_no, order_no, customer_name, chip_model, batch_no, service_type,
                  expected_quantity, received_quantity, status, shipping_locked, risk_level,
                  report_language, warehouse_slot, storage_days, remark, created_by, updated_by, updated_at
                ) values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, warehouseNo);
            ps.setString(2, orderNo);
            ps.setString(3, defaultText(body, "customerName", "未填写客户"));
            ps.setString(4, text(body, "chipModel"));
            ps.setString(5, text(body, "batchNo"));
            ps.setString(6, text(body, "serviceType"));
            ps.setInt(7, number(body, "expectedQuantity"));
            ps.setInt(8, number(body, "receivedQuantity"));
            ps.setString(9, defaultText(body, "status", "已录入"));
            ps.setInt(10, bool(body, "shippingLocked") ? 1 : 0);
            ps.setString(11, defaultText(body, "riskLevel", "正常"));
            ps.setString(12, text(body, "reportLanguage"));
            ps.setString(13, text(body, "warehouseSlot"));
            ps.setInt(14, number(body, "storageDays"));
            ps.setString(15, text(body, "remark"));
            ps.setString(16, operator(body));
            ps.setString(17, operator(body));
            ps.setTimestamp(18, Timestamp.valueOf(LocalDateTime.now()));
            return ps;
        }, keyHolder);
        long id = keyHolder.getKey().longValue();
        log(id, "新建订单", orderNo, operator(body));
        return detail(id);
    }

    @Transactional
    public Map<String, Object> update(long id, Map<String, Object> body) {
        jdbcTemplate.update("""
            update biz_order set
              warehouse_no = ?, order_no = ?, customer_name = ?, chip_model = ?, batch_no = ?,
              service_type = ?, expected_quantity = ?, received_quantity = ?, status = ?,
              shipping_locked = ?, risk_level = ?, report_language = ?, warehouse_slot = ?,
              storage_days = ?, remark = ?, updated_by = ?, updated_at = ?
            where id = ? and deleted = 0
            """,
            defaultText(body, "warehouseNo", value(id, "warehouse_no")),
            defaultText(body, "orderNo", value(id, "order_no")),
            defaultText(body, "customerName", value(id, "customer_name")),
            text(body, "chipModel"),
            text(body, "batchNo"),
            text(body, "serviceType"),
            number(body, "expectedQuantity"),
            number(body, "receivedQuantity"),
            defaultText(body, "status", "已录入"),
            bool(body, "shippingLocked") ? 1 : 0,
            defaultText(body, "riskLevel", "正常"),
            text(body, "reportLanguage"),
            text(body, "warehouseSlot"),
            number(body, "storageDays"),
            text(body, "remark"),
            operator(body),
            Timestamp.valueOf(LocalDateTime.now()),
            id
        );
        log(id, "编辑订单", defaultText(body, "orderNo", ""), operator(body));
        return detail(id);
    }

    public Map<String, Object> detail(long id) {
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("order", jdbcTemplate.queryForMap("select * from biz_order where id = ? and deleted = 0", id));
        data.put("inbounds", children("biz_inbound", id));
        data.put("inspections", children("biz_inspection", id));
        data.put("shippings", children("biz_shipping", id));
        data.put("fees", children("biz_fee", id));
        data.put("instructions", children("biz_instruction", id));
        data.put("exceptions", children("biz_exception_task", id));
        data.put("communications", children("biz_communication", id));
        data.put("files", children("biz_file", id));
        data.put("logs", children("biz_operation_log", id));
        return data;
    }

    @Transactional
    public void delete(long id) {
        jdbcTemplate.update("update biz_order set deleted = 1, updated_at = ? where id = ?", Timestamp.valueOf(LocalDateTime.now()), id);
        log(id, "删除订单", "软删除订单", CurrentUserHolder.username());
    }

    @Transactional
    public Map<String, Object> setShippingLocked(long id, boolean locked) {
        jdbcTemplate.update("update biz_order set shipping_locked = ?, updated_at = ? where id = ?", locked ? 1 : 0, Timestamp.valueOf(LocalDateTime.now()), id);
        log(id, locked ? "标记等通知发货" : "解除等通知发货", "", CurrentUserHolder.username());
        return detail(id);
    }

    @Transactional
    public Map<String, Object> saveInbound(long orderId, Map<String, Object> body) {
        long id = insert("""
            insert into biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            number(body, "expectedQuantity"),
            number(body, "receivedQuantity"),
            text(body, "differenceNote"),
            text(body, "warehouseSlot"),
            Timestamp.valueOf(LocalDateTime.now()),
            text(body, "remark"),
            operator(body)
        );
        jdbcTemplate.update("""
            update biz_order set received_quantity = ?, warehouse_slot = ?, status = ?, updated_at = ? where id = ?
            """,
            number(body, "receivedQuantity"),
            text(body, "warehouseSlot"),
            "已入库",
            Timestamp.valueOf(LocalDateTime.now()),
            orderId
        );
        log(orderId, "入库登记", text(body, "differenceNote"), operator(body));
        return row("biz_inbound", id);
    }

    @Transactional
    public Map<String, Object> addInspection(long orderId, Map<String, Object> body) {
        long id = insert("""
            insert into biz_inspection (order_id, batch_no, inspection_items, sample_quantity, appearance_result, authenticity_result, xray_result, decap_result, report_language, conclusion, created_by)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            text(body, "batchNo"),
            text(body, "inspectionItems"),
            number(body, "sampleQuantity"),
            text(body, "appearanceResult"),
            text(body, "authenticityResult"),
            text(body, "xrayResult"),
            text(body, "decapResult"),
            text(body, "reportLanguage"),
            text(body, "conclusion"),
            operator(body)
        );
        jdbcTemplate.update("update biz_order set status = ?, updated_at = ? where id = ?", "检测完成", Timestamp.valueOf(LocalDateTime.now()), orderId);
        log(orderId, "录入检测结果", text(body, "conclusion"), operator(body));
        return row("biz_inspection", id);
    }

    @Transactional
    public Map<String, Object> addShipping(long orderId, Map<String, Object> body) {
        long id = insert("""
            insert into biz_shipping (order_id, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            text(body, "shippingMethod"),
            text(body, "carrier"),
            text(body, "trackingNo"),
            text(body, "courierAccount"),
            text(body, "receiverCompany"),
            text(body, "receiverName"),
            text(body, "receiverPhone"),
            text(body, "receiverAddress"),
            decimal(body, "freightAmount"),
            Timestamp.valueOf(LocalDateTime.now()),
            text(body, "remark"),
            operator(body)
        );
        jdbcTemplate.update("update biz_order set status = ?, shipping_locked = 0, updated_at = ? where id = ?", "已发货", Timestamp.valueOf(LocalDateTime.now()), orderId);
        log(orderId, "发货登记", text(body, "trackingNo"), operator(body));
        return row("biz_shipping", id);
    }

    public Map<String, Object> addFee(long orderId, Map<String, Object> body) {
        long id = insert("""
            insert into biz_fee (order_id, fee_type, amount, currency, confirmed, remark, created_by)
            values (?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            defaultText(body, "feeType", "其他服务费"),
            decimal(body, "amount"),
            defaultText(body, "currency", "CNY"),
            bool(body, "confirmed") ? 1 : 0,
            text(body, "remark"),
            operator(body)
        );
        log(orderId, "费用登记", defaultText(body, "feeType", ""), operator(body));
        return row("biz_fee", id);
    }

    public Map<String, Object> addInstruction(long orderId, Map<String, Object> body) {
        long id = insert("""
            insert into biz_instruction (order_id, instruction_type, executor_role, content, acceptance_criteria, status, created_by)
            values (?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            defaultText(body, "instructionType", "检测要求"),
            text(body, "executorRole"),
            defaultText(body, "content", "未填写指令内容"),
            text(body, "acceptanceCriteria"),
            defaultText(body, "status", "待处理"),
            operator(body)
        );
        log(orderId, "新增客户指令", defaultText(body, "instructionType", ""), operator(body));
        return row("biz_instruction", id);
    }

    public Map<String, Object> addException(long orderId, Map<String, Object> body) {
        long id = insert("""
            insert into biz_exception_task (order_id, exception_type, level, description, status, owner, solution, created_by)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            defaultText(body, "exceptionType", "客户资料缺失"),
            defaultText(body, "level", "一般"),
            defaultText(body, "description", "未填写异常描述"),
            defaultText(body, "status", "待确认"),
            text(body, "owner"),
            text(body, "solution"),
            operator(body)
        );
        jdbcTemplate.update("update biz_order set risk_level = ?, status = ?, updated_at = ? where id = ?", "高风险", "异常处理中", Timestamp.valueOf(LocalDateTime.now()), orderId);
        log(orderId, "新增异常", defaultText(body, "exceptionType", ""), operator(body));
        return row("biz_exception_task", id);
    }

    public Map<String, Object> addCommunication(long orderId, Map<String, Object> body) {
        long id = insert("""
            insert into biz_communication (order_id, source_role, content, created_by)
            values (?, ?, ?, ?)
            """,
            orderId,
            defaultText(body, "sourceRole", "我方客服"),
            defaultText(body, "content", "未填写沟通内容"),
            operator(body)
        );
        log(orderId, "新增沟通记录", defaultText(body, "sourceRole", ""), operator(body));
        return row("biz_communication", id);
    }

    public Map<String, Object> addFileMeta(long orderId, Map<String, Object> body) {
        long id = insert("""
            insert into biz_file (order_id, biz_type, file_type, original_name, storage_path, file_size, content_type, uploaded_by)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            defaultText(body, "bizType", "单据"),
            defaultText(body, "fileType", "其他附件"),
            defaultText(body, "originalName", "未命名文件"),
            defaultText(body, "storagePath", "/pending"),
            number(body, "fileSize"),
            text(body, "contentType"),
            operator(body)
        );
        log(orderId, "新增文件档案", defaultText(body, "originalName", ""), operator(body));
        return row("biz_file", id);
    }

    public Map<String, Object> updateChildStatus(String table, long id, Map<String, Object> body) {
        jdbcTemplate.update("update " + table + " set status = ? where id = ?", defaultText(body, "status", "已处理"), id);
        return row(table, id);
    }

    public void exportOrder(long id, HttpServletResponse response) {
        Map<String, Object> detail = detail(id);
        Map<String, Object> order = cast(detail.get("order"));
        String fileName = "order-" + order.get("order_no") + ".csv";
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader(
            "Content-Disposition",
            "attachment; filename*=UTF-8''" + URLEncoder.encode(fileName, StandardCharsets.UTF_8)
        );
        try {
            StringBuilder csv = new StringBuilder();
            csv.append('\uFEFF');
            appendSection(csv, "订单基础信息", List.of(order));
            appendSection(csv, "入库记录", castList(detail.get("inbounds")));
            appendSection(csv, "检测记录", castList(detail.get("inspections")));
            appendSection(csv, "发货记录", castList(detail.get("shippings")));
            appendSection(csv, "费用记录", castList(detail.get("fees")));
            appendSection(csv, "客户指令", castList(detail.get("instructions")));
            appendSection(csv, "异常闭环", castList(detail.get("exceptions")));
            appendSection(csv, "沟通记录", castList(detail.get("communications")));
            response.getWriter().write(csv.toString());
            log(id, "导出订单单据", fileName, CurrentUserHolder.username());
        } catch (IOException exception) {
            throw new IllegalStateException("导出订单失败", exception);
        }
    }

    public List<Map<String, Object>> children(String table, long orderId) {
        return jdbcTemplate.queryForList("select * from " + table + " where order_id = ? order by id desc", orderId);
    }

    private String buildWhere(String keyword, String status, String riskLevel, List<Object> params) {
        StringJoiner where = new StringJoiner(" and ");
        where.add("deleted = 0");
        if (keyword != null && !keyword.isBlank()) {
            where.add("(warehouse_no like ? or order_no like ? or customer_name like ? or chip_model like ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (status != null && !status.isBlank()) {
            where.add("status = ?");
            params.add(status);
        }
        if (riskLevel != null && !riskLevel.isBlank()) {
            where.add("risk_level = ?");
            params.add(riskLevel);
        }
        return " where " + where;
    }

    private long insert(String sql, Object... args) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement ps = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            for (int i = 0; i < args.length; i++) {
                ps.setObject(i + 1, args[i]);
            }
            return ps;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }

    private Map<String, Object> row(String table, long id) {
        return jdbcTemplate.queryForMap("select * from " + table + " where id = ?", id);
    }

    private String value(long id, String column) {
        Object value = jdbcTemplate.queryForObject("select " + column + " from biz_order where id = ?", Object.class, id);
        return value == null ? "" : value.toString();
    }

    private void log(long orderId, String action, String content, String operator) {
        jdbcTemplate.update(
            "insert into biz_operation_log (order_id, action, content, operator) values (?, ?, ?, ?)",
            orderId,
            action,
            content,
            operator
        );
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> cast(Object value) {
        return (Map<String, Object>) value;
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> castList(Object value) {
        return (List<Map<String, Object>>) value;
    }

    private void appendSection(StringBuilder csv, String title, List<Map<String, Object>> rows) {
        csv.append("\n").append(escapeCsv(title)).append("\n");
        if (rows == null || rows.isEmpty()) {
            csv.append("暂无记录\n");
            return;
        }
        List<String> headers = new ArrayList<>(rows.get(0).keySet());
        csv.append(String.join(",", headers.stream().map(this::escapeCsv).toList())).append("\n");
        for (Map<String, Object> row : rows) {
            List<String> values = headers.stream().map(header -> escapeCsv(row.get(header))).toList();
            csv.append(String.join(",", values)).append("\n");
        }
    }

    private String escapeCsv(Object value) {
        String text = value == null ? "" : String.valueOf(value);
        if (text.contains(",") || text.contains("\"") || text.contains("\n") || text.contains("\r")) {
            return "\"" + text.replace("\"", "\"\"") + "\"";
        }
        return text;
    }

    private String text(Map<String, Object> body, String key) {
        Object value = body.get(key);
        return value == null ? "" : value.toString().trim();
    }

    private String defaultText(Map<String, Object> body, String key, String defaultValue) {
        String value = text(body, key);
        return value.isBlank() ? defaultValue : value;
    }

    private int number(Map<String, Object> body, String key) {
        Object value = body.get(key);
        if (value == null || value.toString().isBlank()) {
            return 0;
        }
        return Integer.parseInt(value.toString());
    }

    private double decimal(Map<String, Object> body, String key) {
        Object value = body.get(key);
        if (value == null || value.toString().isBlank()) {
            return 0;
        }
        return Double.parseDouble(value.toString());
    }

    private boolean bool(Map<String, Object> body, String key) {
        Object value = body.get(key);
        return value instanceof Boolean bool ? bool : "true".equalsIgnoreCase(String.valueOf(value)) || "1".equals(String.valueOf(value));
    }

    private String operator(Map<String, Object> body) {
        return CurrentUserHolder.username();
    }
}
