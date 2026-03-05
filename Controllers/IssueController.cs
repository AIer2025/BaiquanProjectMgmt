using Microsoft.AspNetCore.Mvc;
using Dapper;
using BaiquanProjectMgmt.Data;
using BaiquanProjectMgmt.Models;

namespace BaiquanProjectMgmt.Controllers;

/// <summary>
/// Open Issue 管理控制器 (9.4)
/// 支持: 创建/查询/更新/关闭/删除/统计
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class IssueController(DbConnectionFactory dbFactory) : ControllerBase
{
    /// <summary>获取项目所有Issue(支持按阶段/状态筛选)</summary>
    [HttpGet("project/{projectId}")]
    public async Task<IActionResult> GetProjectIssues(string projectId,
        [FromQuery] string? phaseCode = null, [FromQuery] string? status = null)
    {
        using var conn = dbFactory.CreateConnection();
        var sql = @"SELECT oi.*, ua.DisplayName AS AssignedToName, uc.DisplayName AS CreatedByName
                    FROM open_issues oi
                    LEFT JOIN users ua ON oi.AssignedTo = ua.UserID
                    LEFT JOIN users uc ON oi.CreatedBy = uc.UserID
                    WHERE oi.ProjectID = @projectId";

        if (!string.IsNullOrEmpty(phaseCode)) sql += " AND oi.PhaseCode = @phaseCode";
        if (!string.IsNullOrEmpty(status)) sql += " AND oi.Status = @status";
        sql += " ORDER BY FIELD(oi.Priority,'Critical','High','Medium','Low'), oi.CreatedAt DESC";

        return Ok(await conn.QueryAsync<OpenIssue>(sql, new { projectId, phaseCode, status }));
    }

    /// <summary>获取Issue统计(按状态/阶段/优先级分组)</summary>
    [HttpGet("project/{projectId}/stats")]
    public async Task<IActionResult> GetIssueStats(string projectId)
    {
        using var conn = dbFactory.CreateConnection();
        var byStatus = await conn.QueryAsync<dynamic>(
            "SELECT Status, COUNT(*) AS Count FROM open_issues WHERE ProjectID=@projectId GROUP BY Status",
            new { projectId });
        var byPhase = await conn.QueryAsync<dynamic>(
            @"SELECT PhaseCode, Status, COUNT(*) AS Count FROM open_issues
              WHERE ProjectID=@projectId GROUP BY PhaseCode, Status ORDER BY PhaseCode",
            new { projectId });
        var byPriority = await conn.QueryAsync<dynamic>(
            "SELECT Priority, COUNT(*) AS Count FROM open_issues WHERE ProjectID=@projectId GROUP BY Priority",
            new { projectId });
        return Ok(new { ByStatus = byStatus, ByPhase = byPhase, ByPriority = byPriority });
    }

    /// <summary>创建Issue</summary>
    [HttpPost]
    public async Task<IActionResult> CreateIssue([FromBody] CreateIssueRequest req)
    {
        using var conn = dbFactory.CreateConnection();
        var id = await conn.QueryFirstAsync<int>(
            @"INSERT INTO open_issues (ProjectID, PhaseCode, IssueTitle, IssueDescription, Priority, AssignedTo, CreatedBy)
              VALUES (@ProjectID, @PhaseCode, @IssueTitle, @IssueDescription, @Priority, @AssignedTo, @CreatedBy);
              SELECT LAST_INSERT_ID()", req);

        await conn.ExecuteAsync(
            "INSERT INTO project_logs (ProjectID, Action, Detail, OperatorID) VALUES (@pid, 'ISSUE_CREATED', @detail, @uid)",
            new { pid = req.ProjectID, detail = $"创建Issue: {req.IssueTitle} [{req.Priority}]", uid = req.CreatedBy });

        return Ok(new { Message = "Issue创建成功", IssueID = id });
    }

    /// <summary>更新Issue(状态/解决方案/负责人/优先级)</summary>
    [HttpPut("{issueId}")]
    public async Task<IActionResult> UpdateIssue(int issueId, [FromBody] UpdateIssueRequest req)
    {
        using var conn = dbFactory.CreateConnection();
        var issue = await conn.QueryFirstOrDefaultAsync<OpenIssue>(
            "SELECT * FROM open_issues WHERE IssueID=@issueId", new { issueId });
        if (issue == null) return NotFound(new { Message = "Issue不存在" });

        var sets = new List<string>();
        if (req.Status != null)
        {
            sets.Add("Status = @Status");
            if (req.Status == "Resolved") sets.Add("ResolvedAt = NOW()");
            if (req.Status == "Closed") sets.Add("ClosedAt = NOW()");
        }
        if (req.Resolution != null) sets.Add("Resolution = @Resolution");
        if (req.AssignedTo != null) sets.Add("AssignedTo = @AssignedTo");
        if (req.Priority != null) sets.Add("Priority = @Priority");

        if (sets.Count == 0) return BadRequest(new { Message = "无更新内容" });

        var sql = $"UPDATE open_issues SET {string.Join(", ", sets)} WHERE IssueID = @issueId";
        await conn.ExecuteAsync(sql, new { req.Status, req.Resolution, req.AssignedTo, req.Priority, issueId });

        await conn.ExecuteAsync(
            "INSERT INTO project_logs (ProjectID, Action, Detail) VALUES (@pid, 'ISSUE_UPDATED', @detail)",
            new { pid = issue.ProjectID, detail = $"Issue#{issueId} 更新: Status={req.Status ?? "不变"}" });

        return Ok(new { Message = "Issue更新成功" });
    }

    /// <summary>删除Issue</summary>
    [HttpDelete("{issueId}")]
    public async Task<IActionResult> DeleteIssue(int issueId)
    {
        using var conn = dbFactory.CreateConnection();
        await conn.ExecuteAsync("DELETE FROM open_issues WHERE IssueID=@issueId", new { issueId });
        return Ok(new { Message = "Issue已删除" });
    }
}
