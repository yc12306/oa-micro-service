package com.oa.system.controller;

import com.oa.common.result.Result;
import com.oa.system.dto.DeptSaveRequest;
import com.oa.system.service.SysDeptService;
import com.oa.system.vo.DeptTreeVO;
import io.swagger.v3.oas.annotations.Operation;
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
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "部门管理", description = "部门树、CRUD（非管理员仅可操作本部门及下级）")
@RestController
@RequestMapping("/system/dept")
@RequiredArgsConstructor
public class SysDeptController {

    private final SysDeptService deptService;

    @Operation(summary = "部门树", description = "非管理员仅可见本部门及下级")
    @GetMapping("/tree")
    public Result<List<DeptTreeVO>> tree() {
        return Result.ok(deptService.getDeptTree());
    }

    @Operation(summary = "部门详情")
    @GetMapping("/{id}")
    public Result<DeptTreeVO> detail(@PathVariable Long id) {
        return Result.ok(deptService.getDeptById(id));
    }

    @Operation(summary = "新增部门")
    @PostMapping
    public Result<Void> create(@Valid @RequestBody DeptSaveRequest request) {
        deptService.createDept(request);
        return Result.ok();
    }

    @Operation(summary = "修改部门")
    @PutMapping
    public Result<Void> update(@Valid @RequestBody DeptSaveRequest request) {
        deptService.updateDept(request);
        return Result.ok();
    }

    @Operation(summary = "删除部门")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        deptService.deleteDept(id);
        return Result.ok();
    }
}
