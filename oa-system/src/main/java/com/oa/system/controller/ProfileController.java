package com.oa.system.controller;

import com.oa.common.context.UserContextHolder;
import com.oa.common.result.Result;
import com.oa.system.dto.PasswordUpdateRequest;
import com.oa.system.dto.UserSaveRequest;
import com.oa.system.service.SysUserService;
import com.oa.system.vo.UserVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@Tag(name = "个人中心", description = "个人信息与密码管理")
@RestController
@RequestMapping("/system/profile")
@RequiredArgsConstructor
public class ProfileController {

    private final SysUserService userService;

    @Operation(summary = "获取个人信息")
    @GetMapping
    public Result<UserVO> getProfile() {
        Long userId = UserContextHolder.require().getUserId();
        return Result.ok(userService.getUserById(userId));
    }

    @Operation(summary = "修改个人信息")
    @PutMapping
    public Result<Void> updateProfile(@Valid @RequestBody UserSaveRequest request) {
        request.setId(UserContextHolder.require().getUserId());
        userService.updateUser(request);
        return Result.ok();
    }

    @Operation(summary = "修改密码")
    @PutMapping("/password")
    public Result<Void> updatePassword(@Valid @RequestBody PasswordUpdateRequest request) {
        Long userId = UserContextHolder.require().getUserId();
        userService.updatePassword(userId, request.getOldPassword(), request.getNewPassword());
        return Result.ok();
    }
}