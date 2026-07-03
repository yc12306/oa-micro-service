package com.oa.common.annotation;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface OperLog {

    String title();

    /** 0其它 1新增 2修改 3删除 4授权 5导出 6导入 7强退 8清空 */
    int businessType() default 0;
}
