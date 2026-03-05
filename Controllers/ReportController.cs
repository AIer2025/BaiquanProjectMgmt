using Microsoft.AspNetCore.Mvc;
using BaiquanProjectMgmt.Services;

namespace BaiquanProjectMgmt.Controllers;

/// <summary>
/// 报表控制器 - 甘特图 / 统计报告 / 仪表盘
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class ReportController(AnalysisService analysisService) : ControllerBase
{
    /// <summary>获取项目甘特图数据（含计划 vs 实绩对比）</summary>
    [HttpGet("{projectId}/gantt")]
    public async Task<IActionResult> GetGantt(string projectId)
    {
        var gantt = await analysisService.GetGanttDataAsync(projectId);
        return Ok(gantt);
    }

    /// <summary>获取单项目统计报告</summary>
    [HttpGet("{projectId}/statistics")]
    public async Task<IActionResult> GetStatistics(string projectId)
    {
        var report = await analysisService.GenerateReportAsync(projectId);
        return Ok(report);
    }

    /// <summary>全局仪表盘（含交付三类分组）</summary>
    [HttpGet("dashboard")]
    public async Task<IActionResult> GetDashboard()
    {
        var summary = await analysisService.GetDashboardAsync();
        return Ok(summary);
    }
}
