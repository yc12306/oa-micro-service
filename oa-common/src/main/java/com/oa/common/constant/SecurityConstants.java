package com.oa.common.constant;

import java.util.List;

public final class SecurityConstants {

    private SecurityConstants() {
    }

    public static final String TOKEN_HEADER = "Authorization";
    public static final String TOKEN_PREFIX = "Bearer ";
    public static final String USER_ID_HEADER = "X-User-Id";
    public static final String USERNAME_HEADER = "X-Username";
    public static final String DEPT_ID_HEADER = "X-Dept-Id";
    public static final String ROLES_HEADER = "X-Roles";

    public static final String ADMIN_ROLE = "admin";

    public static final List<String> WHITE_LIST = List.of(
            "/auth/login",
            "/actuator/**",
            "/doc.html",
            "/webjars/**",
            "/v3/api-docs/**",
            "/swagger-ui/**",
            "/swagger-ui.html",
            "/favicon.ico"
    );

    public static boolean isWhiteListed(String path) {
        if (path == null) {
            return false;
        }
        for (String pattern : WHITE_LIST) {
            if (pattern.endsWith("/**")) {
                String prefix = pattern.substring(0, pattern.length() - 3);
                if (path.startsWith(prefix)) {
                    return true;
                }
            } else if (path.equals(pattern)) {
                return true;
            }
        }
        return false;
    }
}
