package com.oa.system.aspect;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.oa.common.annotation.OperLog;
import com.oa.common.context.UserContext;
import com.oa.common.context.UserContextHolder;
import com.oa.common.result.Result;
import com.oa.system.dto.OperLogRecord;
import com.oa.system.service.SysOperLogService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.JoinPoint;
import org.aspectj.lang.annotation.AfterReturning;
import org.aspectj.lang.annotation.AfterThrowing;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.annotation.Pointcut;
import org.aspectj.lang.reflect.MethodSignature;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.lang.reflect.Method;

@Slf4j
@Aspect
@Component
@RequiredArgsConstructor
public class OperLogAspect {

    private final SysOperLogService operLogService;
    private final ObjectMapper objectMapper;

    @Pointcut("@annotation(com.oa.common.annotation.OperLog)")
    public void operLogPointcut() {
    }

    @AfterReturning(pointcut = "operLogPointcut()", returning = "result")
    public void afterReturning(JoinPoint joinPoint, Object result) {
        handleLog(joinPoint, result, null);
    }

    @AfterThrowing(pointcut = "operLogPointcut()", throwing = "e")
    public void afterThrowing(JoinPoint joinPoint, Exception e) {
        handleLog(joinPoint, null, e);
    }

    private void handleLog(JoinPoint joinPoint, Object result, Exception e) {
        try {
            MethodSignature signature = (MethodSignature) joinPoint.getSignature();
            Method method = signature.getMethod();
            OperLog operLog = method.getAnnotation(OperLog.class);
            if (operLog == null) {
                return;
            }

            ServletRequestAttributes attributes = (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();
            HttpServletRequest request = attributes != null ? attributes.getRequest() : null;
            UserContext context = UserContextHolder.get();

            String jsonResult = null;
            if (result instanceof Result<?> r) {
                jsonResult = objectMapper.writeValueAsString(r);
            }

            String operParam = null;
            if (joinPoint.getArgs() != null && joinPoint.getArgs().length > 0) {
                operParam = objectMapper.writeValueAsString(joinPoint.getArgs()[0]);
            }

            operLogService.saveLog(OperLogRecord.builder()
                    .title(operLog.title())
                    .businessType(operLog.businessType())
                    .method(joinPoint.getTarget().getClass().getName() + "." + method.getName())
                    .requestMethod(request != null ? request.getMethod() : null)
                    .operUserId(context != null ? context.getUserId() : null)
                    .operName(context != null ? context.getUsername() : "anonymous")
                    .deptId(context != null ? context.getDeptId() : null)
                    .operUrl(request != null ? request.getRequestURI() : null)
                    .operIp(request != null ? request.getRemoteAddr() : null)
                    .operParam(operParam)
                    .jsonResult(jsonResult)
                    .status(e == null ? 0 : 1)
                    .errorMsg(e != null ? e.getMessage() : null)
                    .build());
        } catch (Exception ex) {
            log.warn("操作日志记录失败: {}", ex.getMessage());
        }
    }
}
