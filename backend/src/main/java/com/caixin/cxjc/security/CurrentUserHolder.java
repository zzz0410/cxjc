package com.caixin.cxjc.security;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

public final class CurrentUserHolder {
    private CurrentUserHolder() {
    }

    public static CurrentUser currentUser() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !(authentication.getPrincipal() instanceof CurrentUser user)) {
            return new CurrentUser(0, "system", "系统", "SYSTEM");
        }
        return user;
    }

    public static String username() {
        return currentUser().username();
    }
}
