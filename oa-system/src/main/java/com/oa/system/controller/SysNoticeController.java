package com.oa.system.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.oa.common.result.Result;
import com.oa.system.entity.SysNotice;
import com.oa.system.service.DataScopeService;
import com.oa.system.service.SysNoticeService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 公告管理控制器
 */
@Tag(name = "公告管理")
@RestController
@RequestMapping("/notice")
@RequiredArgsConstructor
public class SysNoticeController {

    private final SysNoticeService noticeService;
    private final DataScopeService dataScopeService;

    /**
     * 发布公告（管理员）
     */
    @Operation(summary = "发布公告")
    @PostMapping
    public Result<Void> create(@Valid @RequestBody SysNotice notice) {
        // 只有管理员可以发布公告
        if (!dataScopeService.isAdmin()) {
            return Result.fail(403, "无权限操作，仅管理员可发布公告");
        }
        noticeService.createNotice(notice);
        return Result.ok();
    }

    /**
     * 更新公告（管理员）
     */
    @Operation(summary = "更新公告")
    @PutMapping
    public Result<Void> update(@Valid @RequestBody SysNotice notice) {
        // 只有管理员可以更新公告
        if (!dataScopeService.isAdmin()) {
            return Result.fail(403, "无权限操作，仅管理员可更新公告");
        }
        noticeService.updateNotice(notice);
        return Result.ok();
    }

    /**
     * 删除公告（管理员）
     */
    @Operation(summary = "删除公告")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        // 只有管理员可以删除公告
        if (!dataScopeService.isAdmin()) {
            return Result.fail(403, "无权限操作，仅管理员可删除公告");
        }
        noticeService.deleteNotice(id);
        return Result.ok();
    }

    /**
     * 获取公告详情
     */
    @Operation(summary = "获取公告详情")
    @GetMapping("/{id}")
    public Result<SysNotice> detail(@PathVariable Long id) {
        return Result.ok(noticeService.getNoticeById(id));
    }

    /**
     * 分页查询公告列表
     */
    @Operation(summary = "获取公告列表")
    @GetMapping("/list")
    public Result<IPage<SysNotice>> list(
            @Parameter(description = "页码") @RequestParam(defaultValue = "1") Integer current,
            @Parameter(description = "每页大小") @RequestParam(defaultValue = "10") Integer size,
            @Parameter(description = "标题") @RequestParam(required = false) String title,
            @Parameter(description = "类型") @RequestParam(required = false) String type) {
        Page<SysNotice> page = new Page<>(current, size);
        return Result.ok(noticeService.getNoticeList(page, title, type));
    }

    /**
     * 获取最新公告列表（工作台使用）
     */
    @Operation(summary = "获取最新公告")
    @GetMapping("/latest")
    public Result<List<SysNotice>> latest(
            @Parameter(description = "数量") @RequestParam(defaultValue = "3") Integer limit) {
        return Result.ok(noticeService.getLatestNotices(limit));
    }

    /**
     * 发布公告（草稿→发布）（管理员）
     */
    @Operation(summary = "发布公告")
    @PostMapping("/{id}/publish")
    public Result<Void> publish(@PathVariable Long id) {
        // 只有管理员可以发布公告
        if (!dataScopeService.isAdmin()) {
            return Result.fail(403, "无权限操作，仅管理员可发布公告");
        }
        noticeService.publishNotice(id);
        return Result.ok();
    }

    /**
     * 撤回公告（发布→草稿）（管理员）
     */
    @Operation(summary = "撤回公告")
    @PostMapping("/{id}/unpublish")
    public Result<Void> unpublish(@PathVariable Long id) {
        // 只有管理员可以撤回公告
        if (!dataScopeService.isAdmin()) {
            return Result.fail(403, "无权限操作，仅管理员可撤回公告");
        }
        noticeService.unpublishNotice(id);
        return Result.ok();
    }
}