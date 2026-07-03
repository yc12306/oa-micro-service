package com.oa.system.controller;

import com.oa.common.annotation.OperLog;
import com.oa.common.constant.OperLogConstants;
import com.oa.common.constant.SecurityConstants;
import com.oa.common.result.Result;
import com.oa.system.dto.LoginRequest;
import com.oa.system.dto.LoginResponse;
import com.oa.system.service.AuthService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "认证管理", description = "登录、登出")
@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    @Operation(summary = "用户登录", description = "用户名密码登录，返回 JWT Token")
    @PostMapping("/login")
    public Result<LoginResponse> login(@Valid @RequestBody LoginRequest request) {
        return Result.ok(authService.login(request));
    }

    @Operation(summary = "用户登出", description = "清除 Redis 中的 Token 缓存")
    @OperLog(title = "认证管理", businessType = OperLogConstants.TYPE_FORCE)
    @PostMapping("/logout")
    public Result<Void> logout(@RequestHeader(value = SecurityConstants.TOKEN_HEADER, required = false) String token) {
        authService.logout(token);
        return Result.ok();
    }
}