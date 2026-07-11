package com.oa.gateway.filter;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.oa.common.constant.RedisConstants;
import com.oa.common.constant.SecurityConstants;
import com.oa.common.domain.LoginUser;
import com.oa.common.result.Result;
import com.oa.common.result.ResultCode;
import com.oa.common.utils.JwtUtils;
import io.jsonwebtoken.JwtException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.core.io.buffer.DataBuffer;
import org.springframework.data.redis.core.ReactiveRedisTemplate;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import java.nio.charset.StandardCharsets;

@Slf4j
@Component
@RequiredArgsConstructor
public class JwtAuthGlobalFilter implements GlobalFilter, Ordered {

    private final ReactiveRedisTemplate<String, Object> reactiveRedisTemplate;
    private final ObjectMapper objectMapper;

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest request = exchange.getRequest();
        String path = request.getURI().getPath();

        // 白名单放行
        if (SecurityConstants.isWhiteListed(path)) {
            return chain.filter(exchange);
        }

        // 获取 Token
        String authHeader = request.getHeaders().getFirst(SecurityConstants.TOKEN_HEADER);
        if (!StringUtils.hasText(authHeader) || !authHeader.startsWith(SecurityConstants.TOKEN_PREFIX)) {
            return unauthorized(exchange.getResponse(), "未登录或Token无效");
        }

        String token = authHeader.substring(SecurityConstants.TOKEN_PREFIX.length());
        try {
            if (JwtUtils.isExpired(token)) {
                return unauthorized(exchange.getResponse(), "登录已过期，请重新登录");
            }

            String tokenId = JwtUtils.getTokenId(token);
            Long userId = JwtUtils.getUserId(token);
            String username = JwtUtils.getUsername(token);

            return reactiveRedisTemplate.opsForValue()
                    .get(RedisConstants.loginTokenKey(tokenId))
                    .flatMap(value -> {
                        if (!(value instanceof LoginUser loginUser)) {
                            return unauthorized(exchange.getResponse(), "登录状态已失效，请重新登录");
                        }
                        String roles = loginUser.getRoles() != null
                                ? String.join(",", loginUser.getRoles()) : "";

                        // ✅ 修复：传递所有用户信息和原始 Token 到下游
                        ServerHttpRequest.Builder builder = request.mutate()
                                .header(SecurityConstants.USER_ID_HEADER, String.valueOf(userId))
                                .header(SecurityConstants.USERNAME_HEADER, username)
                                .header(SecurityConstants.ROLES_HEADER, roles)
                                .header(SecurityConstants.TOKEN_HEADER, authHeader);  // ✅ 传递原始 Token

                        if (loginUser.getDeptId() != null) {
                            builder.header(SecurityConstants.DEPT_ID_HEADER, String.valueOf(loginUser.getDeptId()));
                        }
                        return chain.filter(exchange.mutate().request(builder.build()).build());
                    })
                    .switchIfEmpty(unauthorized(exchange.getResponse(), "登录状态已失效，请重新登录"));
        } catch (JwtException | IllegalArgumentException e) {
            log.warn("JWT解析失败: {}", e.getMessage());
            return unauthorized(exchange.getResponse(), "Token无效");
        }
    }

    private Mono<Void> unauthorized(ServerHttpResponse response, String message) {
        response.setStatusCode(HttpStatus.UNAUTHORIZED);
        response.getHeaders().setContentType(MediaType.APPLICATION_JSON);
        Result<Void> body = Result.fail(ResultCode.UNAUTHORIZED.getCode(), message);
        byte[] bytes;
        try {
            bytes = objectMapper.writeValueAsBytes(body);
        } catch (JsonProcessingException e) {
            bytes = "{\"code\":401,\"message\":\"未授权\"}".getBytes(StandardCharsets.UTF_8);
        }
        DataBuffer buffer = response.bufferFactory().wrap(bytes);
        return response.writeWith(Mono.just(buffer));
    }

    @Override
    public int getOrder() {
        return -100;
    }
}