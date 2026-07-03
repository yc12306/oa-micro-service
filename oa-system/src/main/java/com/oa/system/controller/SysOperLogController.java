package com.oa.system.controller;

import com.oa.common.result.Result;
import com.oa.system.service.SysOperLogService;
import com.oa.system.vo.OperLogVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Tag(name = "操作日志", description = "记录接口操作人，非管理员仅看本部门日志")
@RestController
@RequestMapping("/system/operlog")
@RequiredArgsConstructor
public class SysOperLogController {

    private final SysOperLogService operLogService;

    @Operation(summary = "操作日志列表")
    @GetMapping("/list")
    public Result<List<OperLogVO>> list(
            @Parameter(description = "操作人") @RequestParam(required = false) String operName,
            @Parameter(description = "模块标题") @RequestParam(required = false) String title) {
        return Result.ok(operLogService.listLogs(operName, title));
    }
}
