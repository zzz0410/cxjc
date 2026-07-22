package com.caixin.cxjc.order;

import com.caixin.cxjc.common.PageResult;
import com.caixin.cxjc.security.CurrentUserHolder;
import com.lowagie.text.Document;
import com.lowagie.text.Font;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.pdf.BaseFont;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import jakarta.servlet.http.HttpServletResponse;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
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
            ps.setInt(8, 0);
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
              service_type = ?, expected_quantity = ?, status = ?,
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
        data.put("summary", quantitySummary(id));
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
        int inboundQuantity = number(body, "receivedQuantity");
        if (inboundQuantity <= 0) {
            throw new IllegalArgumentException("本次入库数量必须大于 0");
        }
        long id = insert("""
            insert into biz_inbound (order_id, expected_quantity, received_quantity, difference_note, warehouse_slot, inbound_time, remark, created_by)
            values (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            number(body, "expectedQuantity"),
            inboundQuantity,
            text(body, "differenceNote"),
            text(body, "warehouseSlot"),
            Timestamp.valueOf(LocalDateTime.now()),
            text(body, "remark"),
            operator(body)
        );
        int totalInbound = totalInboundQuantity(orderId);
        int expectedQuantity = orderExpectedQuantity(orderId);
        String status = expectedQuantity > 0 && totalInbound < expectedQuantity ? "部分入库" : "已全部入库";
        jdbcTemplate.update("""
            update biz_order set received_quantity = ?, warehouse_slot = ?, status = ?, updated_at = ? where id = ?
            """,
            totalInbound,
            text(body, "warehouseSlot"),
            status,
            Timestamp.valueOf(LocalDateTime.now()),
            orderId
        );
        log(orderId, "入库登记", "本次入库 " + inboundQuantity + "，累计入库 " + totalInbound, operator(body));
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
        int shippingQuantity = number(body, "shippingQuantity");
        if (shippingQuantity <= 0) {
            shippingQuantity = number(body, "quantity");
        }
        if (shippingQuantity <= 0) {
            throw new IllegalArgumentException("本次发货数量必须大于 0");
        }
        int totalInbound = totalInboundQuantity(orderId);
        int totalShippedBefore = totalShippedQuantity(orderId);
        int availableQuantity = totalInbound - totalShippedBefore;
        if (shippingQuantity > availableQuantity) {
            throw new IllegalArgumentException("本次发货数量不能超过剩余可发数量，当前剩余可发 " + availableQuantity);
        }
        long id = insert("""
            insert into biz_shipping (order_id, shipping_quantity, shipping_method, carrier, tracking_no, courier_account, receiver_company, receiver_name, receiver_phone, receiver_address, freight_amount, shipping_time, remark, created_by)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            orderId,
            shippingQuantity,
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
        int totalShipped = totalShippedBefore + shippingQuantity;
        String status = totalShipped < totalInbound ? "部分发货" : "已全部发货";
        jdbcTemplate.update(
            "update biz_order set status = ?, shipped_quantity = ?, shipping_locked = 0, updated_at = ? where id = ?",
            status,
            totalShipped,
            Timestamp.valueOf(LocalDateTime.now()),
            orderId
        );
        log(orderId, "发货登记", "本次发货 " + shippingQuantity + "，累计发货 " + totalShipped + "，运单号：" + text(body, "trackingNo"), operator(body));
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

    @Transactional
    public Map<String, Object> updateChild(String table, long id, Map<String, Object> body) {
        List<String> columns = editableColumns(table);
        if (columns.isEmpty()) {
            throw new IllegalArgumentException("不支持编辑该记录");
        }
        Map<String, Object> before = row(table, id);
        StringJoiner sets = new StringJoiner(", ");
        List<Object> args = new ArrayList<>();
        for (String column : columns) {
            if (body.containsKey(column)) {
                sets.add(column + " = ?");
                args.add(body.get(column));
            }
        }
        if (sets.length() == 0) {
            return before;
        }
        args.add(id);
        jdbcTemplate.update("update " + table + " set " + sets + " where id = ?", args.toArray());
        if ("biz_exception_task".equals(table) && "已关闭".equals(String.valueOf(body.get("status")))) {
            jdbcTemplate.update("update biz_exception_task set closed_at = ? where id = ?", Timestamp.valueOf(LocalDateTime.now()), id);
        }
        long orderId = ((Number) before.get("order_id")).longValue();
        afterChildChanged(table, orderId);
        log(orderId, "编辑" + childName(table), "记录ID：" + id, CurrentUserHolder.username());
        return row(table, id);
    }

    @Transactional
    public void deleteChild(String table, long id) {
        Map<String, Object> before = row(table, id);
        long orderId = ((Number) before.get("order_id")).longValue();
        if ("biz_file".equals(table)) {
            jdbcTemplate.update("update biz_file set deleted = 1 where id = ?", id);
        } else {
            jdbcTemplate.update("delete from " + table + " where id = ?", id);
        }
        afterChildChanged(table, orderId);
        log(orderId, "删除" + childName(table), "记录ID：" + id, CurrentUserHolder.username());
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

    public void exportOrderExcel(long id, HttpServletResponse response) {
        Map<String, Object> detail = detail(id);
        Map<String, Object> order = cast(detail.get("order"));
        String fileName = "order-" + order.get("order_no") + ".xlsx";
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + URLEncoder.encode(fileName, StandardCharsets.UTF_8));
        try (Workbook workbook = new XSSFWorkbook()) {
            appendSheet(workbook, "订单基础信息", List.of(order));
            appendSheet(workbook, "入库记录", castList(detail.get("inbounds")));
            appendSheet(workbook, "检测记录", castList(detail.get("inspections")));
            appendSheet(workbook, "发货记录", castList(detail.get("shippings")));
            appendSheet(workbook, "费用记录", castList(detail.get("fees")));
            appendSheet(workbook, "客户指令", castList(detail.get("instructions")));
            appendSheet(workbook, "异常闭环", castList(detail.get("exceptions")));
            appendSheet(workbook, "沟通记录", castList(detail.get("communications")));
            workbook.write(response.getOutputStream());
            log(id, "导出Excel单据", fileName, CurrentUserHolder.username());
        } catch (IOException exception) {
            throw new IllegalStateException("导出 Excel 失败", exception);
        }
    }

    public void exportOrderPdf(long id, HttpServletResponse response) {
        Map<String, Object> detail = detail(id);
        Map<String, Object> order = cast(detail.get("order"));
        String fileName = "order-" + order.get("order_no") + ".pdf";
        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + URLEncoder.encode(fileName, StandardCharsets.UTF_8));
        try {
            Document document = new Document(PageSize.A4.rotate());
            PdfWriter.getInstance(document, response.getOutputStream());
            document.open();
            Font font = chineseFont();
            document.add(new Paragraph("采芯检测订单单据 - " + order.get("order_no"), font));
            appendPdfSection(document, font, "订单基础信息", List.of(order));
            appendPdfSection(document, font, "入库记录", castList(detail.get("inbounds")));
            appendPdfSection(document, font, "检测记录", castList(detail.get("inspections")));
            appendPdfSection(document, font, "发货记录", castList(detail.get("shippings")));
            appendPdfSection(document, font, "费用记录", castList(detail.get("fees")));
            appendPdfSection(document, font, "客户指令", castList(detail.get("instructions")));
            appendPdfSection(document, font, "异常闭环", castList(detail.get("exceptions")));
            document.close();
            log(id, "导出PDF单据", fileName, CurrentUserHolder.username());
        } catch (Exception exception) {
            throw new IllegalStateException("导出 PDF 失败", exception);
        }
    }

    public List<Map<String, Object>> children(String table, long orderId) {
        if ("biz_file".equals(table)) {
            return jdbcTemplate.queryForList("select * from biz_file where order_id = ? and deleted = 0 order by id desc", orderId);
        }
        return jdbcTemplate.queryForList("select * from " + table + " where order_id = ? order by id desc", orderId);
    }

    private List<String> editableColumns(String table) {
        return switch (table) {
            case "biz_inbound" -> List.of("expected_quantity", "received_quantity", "difference_note", "warehouse_slot", "remark");
            case "biz_inspection" -> List.of("batch_no", "inspection_items", "sample_quantity", "appearance_result", "authenticity_result", "xray_result", "decap_result", "report_language", "conclusion");
            case "biz_shipping" -> List.of("shipping_quantity", "shipping_method", "carrier", "tracking_no", "courier_account", "receiver_company", "receiver_name", "receiver_phone", "receiver_address", "freight_amount", "remark");
            case "biz_fee" -> List.of("fee_type", "amount", "currency", "confirmed", "remark");
            case "biz_instruction" -> List.of("instruction_type", "executor_role", "content", "acceptance_criteria", "status");
            case "biz_exception_task" -> List.of("exception_type", "level", "description", "status", "owner", "solution");
            case "biz_communication" -> List.of("source_role", "content");
            case "biz_file" -> List.of("biz_type", "file_type", "original_name");
            default -> List.of();
        };
    }

    private String childName(String table) {
        return switch (table) {
            case "biz_inbound" -> "入库记录";
            case "biz_inspection" -> "检测记录";
            case "biz_shipping" -> "发货记录";
            case "biz_fee" -> "费用记录";
            case "biz_instruction" -> "客户指令";
            case "biz_exception_task" -> "异常记录";
            case "biz_communication" -> "沟通记录";
            case "biz_file" -> "文件档案";
            default -> "业务记录";
        };
    }

    private void afterChildChanged(String table, long orderId) {
        if ("biz_inbound".equals(table)) {
            int totalInbound = totalInboundQuantity(orderId);
            int expectedQuantity = orderExpectedQuantity(orderId);
            String status = expectedQuantity > 0 && totalInbound < expectedQuantity ? "部分入库" : "已全部入库";
            jdbcTemplate.update(
                "update biz_order set received_quantity = ?, status = ?, updated_at = ? where id = ?",
                totalInbound,
                status,
                Timestamp.valueOf(LocalDateTime.now()),
                orderId
            );
        }
        if ("biz_shipping".equals(table)) {
            int totalInbound = totalInboundQuantity(orderId);
            int totalShipped = totalShippedQuantity(orderId);
            String status = totalShipped <= 0 ? "已全部入库" : (totalShipped < totalInbound ? "部分发货" : "已全部发货");
            jdbcTemplate.update(
                "update biz_order set shipped_quantity = ?, status = ?, updated_at = ? where id = ?",
                totalShipped,
                status,
                Timestamp.valueOf(LocalDateTime.now()),
                orderId
            );
        }
    }

    private Map<String, Object> quantitySummary(long orderId) {
        int expectedQuantity = orderExpectedQuantity(orderId);
        int totalInbound = totalInboundQuantity(orderId);
        int totalShipped = totalShippedQuantity(orderId);
        int availableToShip = Math.max(totalInbound - totalShipped, 0);
        int unreceivedQuantity = Math.max(expectedQuantity - totalInbound, 0);
        Map<String, Object> summary = new LinkedHashMap<>();
        summary.put("expectedQuantity", expectedQuantity);
        summary.put("totalInboundQuantity", totalInbound);
        summary.put("totalShippedQuantity", totalShipped);
        summary.put("availableToShipQuantity", availableToShip);
        summary.put("unreceivedQuantity", unreceivedQuantity);
        summary.put("inboundCompleted", expectedQuantity > 0 && totalInbound >= expectedQuantity);
        summary.put("shippingCompleted", totalInbound > 0 && totalShipped >= totalInbound);
        return summary;
    }

    private int orderExpectedQuantity(long orderId) {
        return intQuery("select expected_quantity from biz_order where id = ?", orderId);
    }

    private int totalInboundQuantity(long orderId) {
        return intQuery("select coalesce(sum(received_quantity), 0) from biz_inbound where order_id = ?", orderId);
    }

    private int totalShippedQuantity(long orderId) {
        return intQuery("select coalesce(sum(shipping_quantity), 0) from biz_shipping where order_id = ?", orderId);
    }

    private int intQuery(String sql, Object... args) {
        Number value = jdbcTemplate.queryForObject(sql, Number.class, args);
        return value == null ? 0 : value.intValue();
    }

    private String buildWhere(String keyword, String status, String riskLevel, List<Object> params) {
        StringJoiner where = new StringJoiner(" and ");
        where.add("deleted = 0");
        if (keyword != null && !keyword.isBlank()) {
            where.add("""
                (warehouse_no like ? or order_no like ? or customer_name like ? or chip_model like ?
                  or exists (
                    select 1 from biz_shipping s
                    where s.order_id = biz_order.id
                      and s.tracking_no like ?
                  ))
                """);
            String like = "%" + keyword.trim() + "%";
            params.add(like);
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
        csv.append(String.join(",", headers.stream().map(header -> escapeCsv(columnLabel(header))).toList())).append("\n");
        for (Map<String, Object> row : rows) {
            List<String> values = headers.stream().map(header -> escapeCsv(row.get(header))).toList();
            csv.append(String.join(",", values)).append("\n");
        }
    }

    private void appendSheet(Workbook workbook, String title, List<Map<String, Object>> rows) {
        Sheet sheet = workbook.createSheet(safeSheetName(title));
        if (rows == null || rows.isEmpty()) {
            sheet.createRow(0).createCell(0).setCellValue("暂无记录");
            return;
        }
        List<String> headers = new ArrayList<>(rows.get(0).keySet());
        Row headerRow = sheet.createRow(0);
        for (int i = 0; i < headers.size(); i++) {
            headerRow.createCell(i).setCellValue(columnLabel(headers.get(i)));
        }
        for (int r = 0; r < rows.size(); r++) {
            Row row = sheet.createRow(r + 1);
            for (int c = 0; c < headers.size(); c++) {
                Cell cell = row.createCell(c);
                Object value = rows.get(r).get(headers.get(c));
                cell.setCellValue(value == null ? "" : String.valueOf(value));
            }
        }
        for (int i = 0; i < Math.min(headers.size(), 20); i++) {
            sheet.autoSizeColumn(i);
        }
    }

    private void appendPdfSection(Document document, Font font, String title, List<Map<String, Object>> rows) throws Exception {
        document.add(new Paragraph(" "));
        document.add(new Paragraph(title, font));
        if (rows == null || rows.isEmpty()) {
            document.add(new Paragraph("暂无记录", font));
            return;
        }
        List<String> headers = new ArrayList<>(rows.get(0).keySet());
        headers = headers.subList(0, Math.min(headers.size(), 8));
        PdfPTable table = new PdfPTable(headers.size());
        table.setWidthPercentage(100);
        for (String header : headers) {
            table.addCell(pdfCell(columnLabel(header), font));
        }
        for (Map<String, Object> row : rows) {
            for (String header : headers) {
                Object value = row.get(header);
                table.addCell(pdfCell(value == null ? "" : String.valueOf(value), font));
            }
        }
        document.add(table);
    }

    private PdfPCell pdfCell(String value, Font font) {
        PdfPCell cell = new PdfPCell(new Paragraph(value, font));
        cell.setPadding(4);
        return cell;
    }

    private Font chineseFont() throws Exception {
        BaseFont baseFont = BaseFont.createFont("STSong-Light", "UniGB-UCS2-H", BaseFont.NOT_EMBEDDED);
        return new Font(baseFont, 9);
    }

    private String safeSheetName(String name) {
        return name.replaceAll("[\\\\/?*\\[\\]:]", "_");
    }

    private String columnLabel(String column) {
        return switch (column) {
            case "id" -> "ID";
            case "order_id" -> "订单ID";
            case "warehouse_no" -> "入仓号";
            case "order_no" -> "订单编号";
            case "customer_name" -> "客户名称";
            case "chip_model" -> "芯片型号";
            case "batch_no" -> "批次";
            case "service_type" -> "服务类型";
            case "expected_quantity" -> "订单数量";
            case "received_quantity" -> "实收数量";
            case "shipped_quantity" -> "已发数量";
            case "shipping_quantity" -> "本次发货数量";
            case "status" -> "状态";
            case "shipping_locked" -> "等通知发货";
            case "risk_level" -> "风险等级";
            case "report_language" -> "报告语言";
            case "warehouse_slot" -> "库位";
            case "storage_days" -> "库龄";
            case "remark" -> "备注";
            case "created_by" -> "创建人";
            case "updated_by" -> "更新人";
            case "created_at" -> "创建时间";
            case "updated_at" -> "更新时间";
            case "difference_note" -> "差异说明";
            case "inbound_time" -> "入库时间";
            case "inspection_items" -> "检测项目";
            case "sample_quantity" -> "抽检数量";
            case "appearance_result" -> "外观判定";
            case "authenticity_result" -> "真伪判定";
            case "xray_result" -> "X-RAY结果";
            case "decap_result" -> "开盖结果";
            case "conclusion" -> "结论";
            case "shipping_method" -> "发货方式";
            case "carrier" -> "物流渠道";
            case "tracking_no" -> "运单号";
            case "courier_account" -> "快递账号";
            case "receiver_company" -> "收件公司";
            case "receiver_name" -> "收件人";
            case "receiver_phone" -> "收件电话";
            case "receiver_address" -> "收件地址";
            case "freight_amount" -> "运费金额";
            case "shipping_time" -> "发货时间";
            case "fee_type" -> "费用类型";
            case "amount" -> "金额";
            case "currency" -> "币种";
            case "confirmed" -> "是否确认";
            case "instruction_type" -> "指令类型";
            case "executor_role" -> "执行方";
            case "content" -> "内容";
            case "acceptance_criteria" -> "验收标准";
            case "exception_type" -> "异常类型";
            case "level" -> "等级";
            case "description" -> "描述";
            case "owner" -> "负责人";
            case "solution" -> "处理方案";
            case "closed_at" -> "关闭时间";
            case "source_role" -> "来源角色";
            case "biz_type" -> "业务类型";
            case "file_type" -> "文件类型";
            case "original_name" -> "文件名";
            case "storage_path" -> "存储路径";
            case "storage_provider" -> "存储方式";
            case "file_size" -> "文件大小";
            case "content_type" -> "文件MIME类型";
            case "uploaded_by" -> "上传人";
            case "uploaded_at" -> "上传时间";
            case "action" -> "操作";
            case "operator" -> "操作人";
            default -> column;
        };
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
