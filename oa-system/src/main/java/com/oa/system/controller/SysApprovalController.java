package com.oa.system.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.oa.common.result.Result;
import com.oa.system.dto.ApprovalHandleDTO;
import com.oa.system.dto.ApprovalSubmitDTO;
import com.oa.system.entity.SysApproval;
import com.oa.system.service.DataScopeService;
import com.oa.system.service.SysApprovalService;
import com.oa.system.vo.ApprovalVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 审批管理控制器
 */
@Tag(name = "审批管理")
@RestController
@RequestMapping("/approval")
@RequiredArgsConstructor
public class SysApprovalController {

    private final SysApprovalService approvalService;
    private final DataScopeService dataScopeService;

    @Operation(summary = "提交申请")
    @PostMapping("/submit")
    public Result<Void> submit(@RequestBody ApprovalSubmitDTO dto) {
        approvalService.submitApproval(dto);
        return Result.ok();
    }

    @Operation(summary = "处理审批")
    @PostMapping("/handle")
    public Result<Void> handle(@RequestBody ApprovalHandleDTO dto) {
        approvalService.handleApproval(dto);
        return Result.ok();
    }

    @Operation(summary = "撤销申请")
    @DeleteMapping("/{id}")
    public Result<Void> revoke(@PathVariable Long id) {
        approvalService.revokeApproval(id);
        return Result.ok();
    }

    @Operation(summary = "获取审批列表")
    @GetMapping("/list")
    public Result<IPage<ApprovalVO>> list(@RequestParam(defaultValue = "1") Integer current,
                                          @RequestParam(defaultValue = "10") Integer size) {
        Page<SysApproval> page = new Page<>(current, size);

        // 🔥 根据角色严格区分
        if (dataScopeService.isAdmin()) {
            // 管理员：查看所有申请
            return Result.ok(approvalService.getAllApprovals(page));
        } else if (dataScopeService.isManager()) {
            // 部门经理：查看本部门所有申请
            return Result.ok(approvalService.getDeptPendingApprovals(page));
        } else {
            // 普通员工：仅查看自己的申请
            return Result.ok(approvalService.getMyApprovals(page));
        }
    }
}