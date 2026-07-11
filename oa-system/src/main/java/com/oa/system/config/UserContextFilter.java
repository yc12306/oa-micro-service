package com.oa.system.config;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.oa.common.constant.SecurityConstants;
import com.oa.common.context.UserContext;
import com.oa.common.context.UserContextHolder;
import com.oa.common.utils.JwtUtils;
import com.oa.system.entity.SysUser;
import com.oa.system.mapper.SysUserMapper;
import jakarta.servlet.*;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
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
@RequiredArgsConstructor
public class UserContextFilter implements Filter {

    private final SysUserMapper userMapper;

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
                    token = token.substring(SecurityConstants.TOKEN_PREFIX.length());
                    try {
                        Long userId = JwtUtils.getUserId(token);
                        if (userId != null) {
                            userIdStr = String.valueOf(userId);
                            username = JwtUtils.getUsername(token);
                            String roles = JwtUtils.getRoles(token);
                            if (StringUtils.hasText(roles)) {
                                rolesStr = roles;
                            }
                            // 🔥 注意：JwtUtils 没有 getDeptId 方法，忽略 Token 中的 deptId
                            // 后续通过数据库兜底查询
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

                // 🔥 优先使用请求头中的 deptId，否则从数据库兜底查询
                if (StringUtils.hasText(deptIdStr)) {
                    context.setDeptId(Long.parseLong(deptIdStr));
                } else {
                    try {
                        // 从数据库查询用户的部门ID
                        SysUser user = userMapper.selectOne(
                                new LambdaQueryWrapper<SysUser>()
                                        .select(SysUser::getDeptId)
                                        .eq(SysUser::getId, context.getUserId())
                        );
                        if (user != null && user.getDeptId() != null) {
                            context.setDeptId(user.getDeptId());
                            log.debug("从数据库查询用户[{}]的部门: {}", context.getUserId(), user.getDeptId());
                        } else {
                            log.warn("用户[{}]未分配部门", context.getUserId());
                        }
                    } catch (Exception e) {
                        log.warn("查询用户部门失败: {}", e.getMessage());
                    }
                }

                // 解析角色
                if (StringUtils.hasText(rolesStr)) {
                    String[] roleArray = rolesStr.split(",");
                    Set<String> roles = new HashSet<>();
                    for (String role : roleArray) {
                        String trimmed = role.trim();
                        if (!trimmed.isEmpty()) {
                            roles.add(trimmed.toLowerCase());
                        }
                    }
                    context.setRoles(roles);
                } else {
                    context.setRoles(Collections.emptySet());
                }

                UserContextHolder.set(context);
                log.debug("用户上下文已设置: userId={}, username={}, deptId={}, roles={}",
                        userIdStr, username, context.getDeptId(), context.getRoles());
            }

            chain.doFilter(request, response);

        } finally {
            UserContextHolder.clear();
        }
    }
}