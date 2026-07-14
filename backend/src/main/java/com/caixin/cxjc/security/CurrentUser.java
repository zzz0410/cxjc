package com.caixin.cxjc.security;

public record CurrentUser(long id, String username, String realName, String roleCode) {
    public String roleName() {
        return switch (roleCode) {
            case "ADMIN" -> "系统管理员";
            case "SERVICE" -> "我方客服";
            case "HUATONG" -> "香港华通物流";
            case "INSPECTION" -> "深圳采芯检测";
            default -> roleCode;
        };
    }
}
