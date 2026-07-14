package com.caixin.cxjc.auth;

import com.caixin.cxjc.common.ApiResponse;
import com.caixin.cxjc.security.CurrentUser;
import com.caixin.cxjc.security.CurrentUserHolder;
import com.caixin.cxjc.security.JwtService;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.GetMapping;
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
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthController(JdbcTemplate jdbcTemplate, PasswordEncoder passwordEncoder, JwtService jwtService) {
        this.jdbcTemplate = jdbcTemplate;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @PostMapping("/login")
    public ApiResponse<Map<String, Object>> login(@RequestBody Map<String, Object> body) {
        String username = text(body, "username");
        String password = text(body, "password");
        Map<String, Object> user = loadUser(username);
        if (!matches(password, String.valueOf(user.get("password")))) {
            writeLoginLog(username, false, "密码错误");
            throw new IllegalArgumentException("账号或密码错误");
        }
        upgradeLegacyPassword(username, password, String.valueOf(user.get("password")));
        jdbcTemplate.update("update sys_user set last_login_at = now() where username = ?", username);
        writeLoginLog(username, true, "登录成功");

        CurrentUser currentUser = new CurrentUser(
            ((Number) user.get("id")).longValue(),
            String.valueOf(user.get("username")),
            String.valueOf(user.get("real_name")),
            String.valueOf(user.get("role_code"))
        );
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("token", jwtService.createToken(currentUser));
        data.put("user", toUserMap(currentUser));
        return ApiResponse.ok(data);
    }

    @GetMapping("/me")
    public ApiResponse<Map<String, Object>> me() {
        return ApiResponse.ok(toUserMap(CurrentUserHolder.currentUser()));
    }

    private Map<String, Object> loadUser(String username) {
        try {
            return jdbcTemplate.queryForMap(
                "select id, username, password, real_name, role_code from sys_user where username = ? and enabled = 1",
                username
            );
        } catch (EmptyResultDataAccessException exception) {
            writeLoginLog(username, false, "账号不存在或已停用");
            throw new IllegalArgumentException("账号或密码错误");
        }
    }

    private boolean matches(String rawPassword, String storedPassword) {
        if (storedPassword.startsWith("$2a$") || storedPassword.startsWith("$2b$") || storedPassword.startsWith("$2y$")) {
            return passwordEncoder.matches(rawPassword, storedPassword);
        }
        return rawPassword.equals(storedPassword);
    }

    private void upgradeLegacyPassword(String username, String rawPassword, String storedPassword) {
        if (!storedPassword.startsWith("$2")) {
            jdbcTemplate.update("update sys_user set password = ? where username = ?", passwordEncoder.encode(rawPassword), username);
        }
    }

    private void writeLoginLog(String username, boolean success, String message) {
        try {
            jdbcTemplate.update(
                "insert into sys_login_log (username, success, message) values (?, ?, ?)",
                username,
                success ? 1 : 0,
                message
            );
        } catch (Exception ignored) {
            // Login must still work when old databases have not applied the optional log table yet.
        }
    }

    private Map<String, Object> toUserMap(CurrentUser user) {
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("id", user.id());
        data.put("username", user.username());
        data.put("real_name", user.realName());
        data.put("role_code", user.roleCode());
        data.put("role_name", user.roleName());
        return data;
    }

    private String text(Map<String, Object> body, String key) {
        Object value = body.get(key);
        return value == null ? "" : value.toString().trim();
    }
}
