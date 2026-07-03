package com.oa.common.context;

public final class UserContextHolder {

    private static final ThreadLocal<UserContext> CONTEXT = new ThreadLocal<>();

    private UserContextHolder() {
    }

    public static void set(UserContext context) {
        CONTEXT.set(context);
    }

    public static UserContext get() {
        return CONTEXT.get();
    }

    public static UserContext require() {
        UserContext context = CONTEXT.get();
        if (context == null) {
            throw new IllegalStateException("未获取到登录用户信息");
        }
        return context;
    }

    public static void clear() {
        CONTEXT.remove();
    }
}
