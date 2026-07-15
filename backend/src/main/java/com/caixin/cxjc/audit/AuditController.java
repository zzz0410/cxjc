package com.caixin.cxjc.audit;

import com.caixin.cxjc.common.ApiResponse;
import com.caixin.cxjc.common.PageResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/audit")
@PreAuthorize("@permissionService.has('audit:view')")
public class AuditController {
    private final JdbcTemplate jdbcTemplate;

    public AuditController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/operation-logs")
    public ApiResponse<PageResult<Map<String, Object>>> operationLogs(
        @RequestParam(defaultValue = "") String keyword,
        @RequestParam(defaultValue = "") String operator,
        @RequestParam(defaultValue = "1") int page,
        @RequestParam(defaultValue = "20") int size
    ) {
        List<Object> params = new ArrayList<>();
        StringBuilder where = new StringBuilder(" where 1 = 1");
        if (!keyword.isBlank()) {
            where.append(" and (action like ? or content like ?)");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }
        if (!operator.isBlank()) {
            where.append(" and operator = ?");
            params.add(operator);
        }
        long total = jdbcTemplate.queryForObject("select count(*) from biz_operation_log" + where, Long.class, params.toArray());
        params.add(size);
        params.add((page - 1) * size);
        List<Map<String, Object>> records = jdbcTemplate.queryForList(
            "select * from biz_operation_log" + where + " order by created_at desc, id desc limit ? offset ?",
            params.toArray()
        );
        return ApiResponse.ok(new PageResult<>(records, total, page, size));
    }

    @GetMapping("/login-logs")
    @PreAuthorize("@permissionService.has('system:manage')")
    public ApiResponse<PageResult<Map<String, Object>>> loginLogs(
        @RequestParam(defaultValue = "") String username,
        @RequestParam(defaultValue = "1") int page,
        @RequestParam(defaultValue = "20") int size
    ) {
        List<Object> params = new ArrayList<>();
        StringBuilder where = new StringBuilder(" where 1 = 1");
        if (!username.isBlank()) {
            where.append(" and username = ?");
            params.add(username);
        }
        long total = jdbcTemplate.queryForObject("select count(*) from sys_login_log" + where, Long.class, params.toArray());
        params.add(size);
        params.add((page - 1) * size);
        List<Map<String, Object>> records = jdbcTemplate.queryForList(
            "select * from sys_login_log" + where + " order by login_at desc, id desc limit ? offset ?",
            params.toArray()
        );
        return ApiResponse.ok(new PageResult<>(records, total, page, size));
    }
}
