package com.caixin.cxjc.auth;

import com.caixin.cxjc.common.ApiResponse;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final JdbcTemplate jdbcTemplate;

    public AuthController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @PostMapping("/login")
    public ApiResponse<Map<String, Object>> login(@RequestBody Map<String, Object> body) {
        String username = text(body, "username");
        String password = text(body, "password");
        Map<String, Object> user = jdbcTemplate.queryForMap(
            "select id, username, real_name, role_code from sys_user where username = ? and password = ? and enabled = 1",
            username,
            password
        );
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("token", "dev-token-" + user.get("username"));
        data.put("user", user);
        return ApiResponse.ok(data);
    }

    private String text(Map<String, Object> body, String key) {
        Object value = body.get(key);
        return value == null ? "" : value.toString().trim();
    }
}
