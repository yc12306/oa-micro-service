package com.oa.common.constant;

public final class RedisConstants {

    private RedisConstants() {
    }

    public static final String LOGIN_TOKEN_PREFIX = "login:token:";
    public static final String LOGIN_USER_PREFIX = "login:user:";

    public static String loginTokenKey(String uuid) {
        return LOGIN_TOKEN_PREFIX + uuid;
    }

    public static String loginUserKey(Long userId) {
        return LOGIN_USER_PREFIX + userId;
    }
}
