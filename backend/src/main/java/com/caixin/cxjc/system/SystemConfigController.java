package com.caixin.cxjc.system;

import com.caixin.cxjc.common.ApiResponse;
import com.caixin.cxjc.common.PageResult;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/system")
@PreAuthorize("@permissionService.has('system:manage')")
public class SystemConfigController {
    private final JdbcTemplate jdbcTemplate;

    public SystemConfigController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/dicts")
    public ApiResponse<PageResult<Map<String, Object>>> dicts(
        @RequestParam(defaultValue = "") String type,
        @RequestParam(defaultValue = "") String keyword,
        @RequestParam(defaultValue = "1") int page,
        @RequestParam(defaultValue = "20") int size
    ) {
        List<Object> params = new ArrayList<>();
        StringBuilder where = new StringBuilder(" where deleted = 0");
        if (!type.isBlank()) {
            where.append(" and dict_type = ?");
            params.add(type);
        }
        if (!keyword.isBlank()) {
            where.append(" and (dict_label like ? or dict_value like ?)");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }
        long total = jdbcTemplate.queryForObject("select count(*) from sys_dict" + where, Long.class, params.toArray());
        params.add(size);
        params.add((page - 1) * size);
        List<Map<String, Object>> records = jdbcTemplate.queryForList(
            "select * from sys_dict" + where + " order by dict_type, sort_order, id limit ? offset ?",
            params.toArray()
        );
        return ApiResponse.ok(new PageResult<>(records, total, page, size));
    }

    @PostMapping("/dicts")
    public ApiResponse<Map<String, Object>> createDict(@RequestBody Map<String, Object> body) {
        jdbcTemplate.update("""
            insert into sys_dict (dict_type, dict_label, dict_value, sort_order, enabled, remark)
            values (?, ?, ?, ?, ?, ?)
            """,
            text(body, "dictType"),
            text(body, "dictLabel"),
            text(body, "dictValue"),
            number(body, "sortOrder"),
            bool(body, "enabled") ? 1 : 0,
            text(body, "remark")
        );
        Long id = jdbcTemplate.queryForObject("select last_insert_id()", Long.class);
        return ApiResponse.ok(jdbcTemplate.queryForMap("select * from sys_dict where id = ?", id));
    }

    @PutMapping("/dicts/{id}")
    public ApiResponse<Map<String, Object>> updateDict(@PathVariable long id, @RequestBody Map<String, Object> body) {
        jdbcTemplate.update("""
            update sys_dict set dict_type = ?, dict_label = ?, dict_value = ?, sort_order = ?, enabled = ?, remark = ?
            where id = ?
            """,
            text(body, "dictType"),
            text(body, "dictLabel"),
            text(body, "dictValue"),
            number(body, "sortOrder"),
            bool(body, "enabled") ? 1 : 0,
            text(body, "remark"),
            id
        );
        return ApiResponse.ok(jdbcTemplate.queryForMap("select * from sys_dict where id = ?", id));
    }

    @DeleteMapping("/dicts/{id}")
    public ApiResponse<Void> deleteDict(@PathVariable long id) {
        jdbcTemplate.update("update sys_dict set deleted = 1 where id = ?", id);
        return ApiResponse.ok(null);
    }

    @GetMapping("/roles")
    public ApiResponse<List<Map<String, Object>>> roles() {
        return ApiResponse.ok(jdbcTemplate.queryForList("select * from sys_role order by sort_order, id"));
    }

    @GetMapping("/permissions")
    public ApiResponse<List<Map<String, Object>>> permissions() {
        return ApiResponse.ok(jdbcTemplate.queryForList("select * from sys_permission order by module_name, sort_order, id"));
    }

    @GetMapping("/roles/{roleCode}/permissions")
    public ApiResponse<List<String>> rolePermissions(@PathVariable String roleCode) {
        return ApiResponse.ok(jdbcTemplate.queryForList(
            "select permission_code from sys_role_permission where role_code = ? order by permission_code",
            String.class,
            roleCode
        ));
    }

    @PutMapping("/roles/{roleCode}/permissions")
    public ApiResponse<Void> updateRolePermissions(@PathVariable String roleCode, @RequestBody Map<String, Object> body) {
        jdbcTemplate.update("delete from sys_role_permission where role_code = ?", roleCode);
        Object values = body.get("permissionCodes");
        if (values instanceof List<?> list) {
            for (Object code : list) {
                jdbcTemplate.update(
                    "insert into sys_role_permission (role_code, permission_code) values (?, ?)",
                    roleCode,
                    String.valueOf(code)
                );
            }
        }
        return ApiResponse.ok(null);
    }

    @GetMapping("/users")
    public ApiResponse<List<Map<String, Object>>> users() {
        return ApiResponse.ok(jdbcTemplate.queryForList(
            "select id, username, real_name, role_code, enabled, last_login_at, created_at from sys_user order by id"
        ));
    }

    @PutMapping("/users/{id}/role")
    public ApiResponse<Void> updateUserRole(@PathVariable long id, @RequestBody Map<String, Object> body) {
        jdbcTemplate.update("update sys_user set role_code = ? where id = ?", text(body, "roleCode"), id);
        return ApiResponse.ok(null);
    }

    private String text(Map<String, Object> body, String key) {
        Object value = body.get(key);
        return value == null ? "" : value.toString().trim();
    }

    private int number(Map<String, Object> body, String key) {
        Object value = body.get(key);
        if (value == null || value.toString().isBlank()) {
            return 0;
        }
        return Integer.parseInt(value.toString());
    }

    private boolean bool(Map<String, Object> body, String key) {
        Object value = body.get(key);
        return value instanceof Boolean bool ? bool : "true".equalsIgnoreCase(String.valueOf(value)) || "1".equals(String.valueOf(value));
    }
}
