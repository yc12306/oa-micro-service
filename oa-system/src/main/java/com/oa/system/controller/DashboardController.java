package com.oa.system.controller;

import com.oa.common.result.Result;
import com.oa.system.service.DashboardService;
import com.oa.system.vo.DashboardVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 工作台控制器
 */
@Tag(name = "工作台")
@RestController
@RequestMapping("/dashboard")
@RequiredArgsConstructor
public class DashboardController {

    private final DashboardService dashboardService;

    @Operation(summary = "获取工作台统计数据")
    @GetMapping("/statistics")
    public Result<DashboardVO> statistics() {
        return Result.ok(dashboardService.getStatistics());
    }
}