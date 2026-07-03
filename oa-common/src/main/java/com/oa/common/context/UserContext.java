package com.oa.common.context;

import com.oa.common.constant.SecurityConstants;
import lombok.Data;

import java.util.Arrays;
import java.util.Collections;
import java.util.HashSet;
import java.util.Set;

@Data
public class UserContext {

    private Long userId;
    private String username;
    private Long deptId;
    private Set<String> roles = new HashSet<>();

    public boolean isAdmin() {
        return roles != null && roles.contains(SecurityConstants.ADMIN_ROLE);
    }

    public static UserContext fromHeaders(Long userId, String username, Long deptId, String rolesHeader) {
        UserContext context = new UserContext();
        context.setUserId(userId);
        context.setUsername(username);
        context.setDeptId(deptId);
        if (rolesHeader != null && !rolesHeader.isBlank()) {
            context.setRoles(new HashSet<>(Arrays.asList(rolesHeader.split(","))));
        } else {
            context.setRoles(Collections.emptySet());
        }
        return context;
    }
}