package com.oa.system.controller;

import com.oa.common.result.Result;
import com.oa.system.service.SysMenuService;
import com.oa.system.vo.MenuVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Set;

@Tag(name = "菜单管理", description = "动态菜单与权限")
@RestController
@RequestMapping("/system/menu")
@RequiredArgsConstructor
public class SysMenuController {

    private final SysMenuService menuService;

    @Operation(summary = "获取当前用户菜单树")
    @GetMapping("/tree")
    public Result<List<MenuVO>> getUserMenuTree() {
        return Result.ok(menuService.getUserMenuTree());
    }

    @Operation(summary = "获取当前用户权限标识")
    @GetMapping("/permissions")
    public Result<Set<String>> getUserPermissions() {
        return Result.ok(menuService.getUserPermissions());
    }
}