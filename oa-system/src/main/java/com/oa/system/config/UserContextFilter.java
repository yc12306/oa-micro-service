package com.oa.system.config;

import com.oa.common.constant.SecurityConstants;
import com.oa.common.context.UserContext;
import com.oa.common.context.UserContextHolder;
import com.oa.common.utils.JwtUtils;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.io.IOException;
import java.util.Collections;
import java.util.HashSet;
import java.util.Set;

@Slf4j
@Component
@Order(1)
public class UserContextFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;

        try {
            // 1. 从请求头获取用户信息
            String userIdStr = httpRequest.getHeader(SecurityConstants.USER_ID_HEADER);
            String username = httpRequest.getHeader(SecurityConstants.USERNAME_HEADER);
            String rolesStr = httpRequest.getHeader(SecurityConstants.ROLES_HEADER);
            String deptIdStr = httpRequest.getHeader(SecurityConstants.DEPT_ID_HEADER);

            // 2. 如果 Header 中没有，从 Token 解析
            if (!StringUtils.hasText(userIdStr)) {
                String token = httpRequest.getHeader(SecurityConstants.TOKEN_HEADER);
                if (StringUtils.hasText(token) && token.startsWith(SecurityConstants.TOKEN_PREFIX)) {
                    token = token.substring(7);
                    try {
                        Long userId = JwtUtils.getUserId(token);
                        if (userId != null) {
                            userIdStr = String.valueOf(userId);
                            username = JwtUtils.getUsername(token);
                            String roles = JwtUtils.getRoles(token);
                            if (StringUtils.hasText(roles)) {
                                rolesStr = roles;
                            }
                            log.debug("从 Token 解析用户信息: userId={}, username={}", userId, username);
                        }
                    } catch (Exception e) {
                        log.debug("Token 解析失败: {}", e.getMessage());
                    }
                }
            }

            // 3. 存入上下文
            if (StringUtils.hasText(userIdStr)) {
                UserContext context = new UserContext();
                context.setUserId(Long.parseLong(userIdStr));
                context.setUsername(username);

                if (StringUtils.hasText(deptIdStr)) {
                    context.setDeptId(Long.parseLong(deptIdStr));
                }

                if (StringUtils.hasText(rolesStr)) {
                    String[] roleArray = rolesStr.split(",");
                    Set<String> roles = new HashSet<>();
                    for (String role : roleArray) {
                        String trimmed = role.trim();
                        if (!trimmed.isEmpty()) {
                            // 关键修复：统一转换为小写，确保与 isAdmin() 中的 "admin" 匹配
                            roles.add(trimmed.toLowerCase());
                        }
                    }
                    context.setRoles(roles);
                } else {
                    context.setRoles(Collections.emptySet());
                }

                UserContextHolder.set(context);
                log.debug("用户上下文已设置: userId={}, username={}, deptId={}, roles={}",
                        userIdStr, username, deptIdStr, context.getRoles());
            }

            chain.doFilter(request, response);

        } finally {
            UserContextHolder.clear();
        }
    }
}