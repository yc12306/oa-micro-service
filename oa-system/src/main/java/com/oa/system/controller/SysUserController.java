package com.oa.system.controller;

import com.oa.common.result.Result;
import com.oa.system.dto.UserRoleAssignRequest;
import com.oa.system.dto.UserSaveRequest;
import com.oa.system.service.SysUserService;
import com.oa.system.vo.UserVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "用户管理", description = "用户 CRUD、角色分配（受数据权限控制）")
@RestController
@RequestMapping("/system/user")
@RequiredArgsConstructor
public class SysUserController {

    private final SysUserService userService;

    @Operation(summary = "用户列表", description = "非管理员仅可查看本部门用户")
    @GetMapping("/list")
    public Result<List<UserVO>> list(
            @Parameter(description = "用户名模糊查询") @RequestParam(required = false) String username,
            @Parameter(description = "部门ID") @RequestParam(required = false) Long deptId) {
        return Result.ok(userService.listUsers(username, deptId));
    }

    @Operation(summary = "用户详情")
    @GetMapping("/{id}")
    public Result<UserVO> detail(@PathVariable Long id) {
        return Result.ok(userService.getUserById(id));
    }

    @Operation(summary = "新增用户")
    @PostMapping
    public Result<Void> create(@Valid @RequestBody UserSaveRequest request) {
        userService.createUser(request);
        return Result.ok();
    }

    @Operation(summary = "修改用户")
    @PutMapping
    public Result<Void> update(@Valid @RequestBody UserSaveRequest request) {
        userService.updateUser(request);
        return Result.ok();
    }

    @Operation(summary = "删除用户")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        userService.deleteUser(id);
        return Result.ok();
    }

    @Operation(summary = "分配角色")
    @PutMapping("/roles")
    public Result<Void> assignRoles(@Valid @RequestBody UserRoleAssignRequest request) {
        userService.assignRoles(request);
        return Result.ok();
    }
}
