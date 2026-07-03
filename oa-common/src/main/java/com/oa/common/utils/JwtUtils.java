package com.oa.common.utils;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.HashSet;
import java.util.Set;
import java.util.UUID;

public final class JwtUtils {

    private static final String SECRET = "oa-micro-service-jwt-secret-key-2024-very-long";
    private static final long EXPIRE_MILLIS = 24 * 60 * 60 * 1000L;

    private JwtUtils() {
    }

    private static SecretKey secretKey() {
        return Keys.hmacShaKeyFor(SECRET.getBytes(StandardCharsets.UTF_8));
    }

    public static String createToken(Long userId, String username) {
        String uuid = UUID.randomUUID().toString().replace("-", "");
        Date now = new Date();
        Date expire = new Date(now.getTime() + EXPIRE_MILLIS);
        return Jwts.builder()
                .id(uuid)
                .subject(String.valueOf(userId))
                .claim("username", username)
                .issuedAt(now)
                .expiration(expire)
                .signWith(secretKey())
                .compact();
    }

    /**
     * 创建带角色的 Token（用于登录时存储角色信息）
     */
    public static String createToken(Long userId, String username, Set<String> roles) {
        String uuid = UUID.randomUUID().toString().replace("-", "");
        Date now = new Date();
        Date expire = new Date(now.getTime() + EXPIRE_MILLIS);
        String rolesStr = String.join(",", roles);
        return Jwts.builder()
                .id(uuid)
                .subject(String.valueOf(userId))
                .claim("username", username)
                .claim("roles", rolesStr)
                .issuedAt(now)
                .expiration(expire)
                .signWith(secretKey())
                .compact();
    }

    public static Claims parseToken(String token) {
        return Jwts.parser()
                .verifyWith(secretKey())
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public static String getTokenId(String token) {
        return parseToken(token).getId();
    }

    public static Long getUserId(String token) {
        return Long.valueOf(parseToken(token).getSubject());
    }

    public static String getUsername(String token) {
        Object username = parseToken(token).get("username");
        return username == null ? null : username.toString();
    }

    /**
     * 从 Token 中获取角色字符串
     */
    public static String getRoles(String token) {
        Object roles = parseToken(token).get("roles");
        return roles == null ? null : roles.toString();
    }

    /**
     * 从 Token 中获取角色集合
     */
    public static Set<String> getRoleSet(String token) {
        String rolesStr = getRoles(token);
        if (rolesStr == null || rolesStr.isEmpty()) {
            return new HashSet<>();
        }
        String[] roleArray = rolesStr.split(",");
        Set<String> roleSet = new HashSet<>();
        for (String role : roleArray) {
            if (!role.isEmpty()) {
                roleSet.add(role.trim());
            }
        }
        return roleSet;
    }

    public static boolean isExpired(String token) {
        Date expiration = parseToken(token).getExpiration();
        return expiration.before(new Date());
    }

    public static long getExpireSeconds() {
        return EXPIRE_MILLIS / 1000;
    }
}