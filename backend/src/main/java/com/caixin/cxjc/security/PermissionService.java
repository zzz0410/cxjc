package com.caixin.cxjc.security;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

@Service("permissionService")
public class PermissionService {
    private final JdbcTemplate jdbcTemplate;

    public PermissionService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public boolean has(String permissionCode) {
        CurrentUser user = CurrentUserHolder.currentUser();
        if ("ADMIN".equals(user.roleCode())) {
            return true;
        }
        Integer count = jdbcTemplate.queryForObject(
            "select count(*) from sys_role_permission where role_code = ? and permission_code = ?",
            Integer.class,
            user.roleCode(),
            permissionCode
        );
        return count != null && count > 0;
    }
}
