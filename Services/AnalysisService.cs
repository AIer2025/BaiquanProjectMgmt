using Dapper;
using BaiquanProjectMgmt.Data;
using BaiquanProjectMgmt.Models;

namespace BaiquanProjectMgmt.Services;

/// <summary>
/// 项目分析与统计服务
/// 负责生成项目统计报告、甘特图数据、全局仪表盘（含交付项目三类分组）
/// </summary>
public class AnalysisService(DbConnectionFactory dbFactory)
{
    // 交付项目8阶段顺序
    private static readonly string[] DlPhaseOrder = ["PRP", "HIP", "ICP", "SDP", "ODP", "MVP", "FVP", "CDP"];
    // 研发项目6阶段顺序
    private static readonly string[] RdPhaseOrder = ["AIP", "PCP", "UTP", "ITP", "SHP", "PDP"];

    // ================================================================
    // 1. 单个项目统计报告
    // ================================================================
    public async Task<ProjectStatisticsReport> GenerateReportAsync(string projectId)
    {
        using var conn = dbFactory.CreateConnection();

        var project = await conn.QueryFirstOrDefaultAsync<dynamic>(
            @"SELECT p.*,
                     pm.DisplayName AS PMName, hw.DisplayName AS HWName,
                     sw.DisplayName AS SWName, de.DisplayName AS DEName
              FROM projects p
              LEFT JOIN users pm ON p.ProjectManagerID = pm.UserID
              LEFT JOIN users hw ON p.HardwareLeaderID = hw.UserID
              LEFT JOIN users sw ON p.SoftwareLeaderID = sw.UserID
              LEFT JOIN users de ON p.DeliveryEngineerID = de.UserID
              WHERE p.ProjectID = @projectId", new { projectId });

        if (project == null)
            return new ProjectStatisticsReport { ProjectID = projectId };

        var report = new ProjectStatisticsReport
        {
            ProjectID = project.ProjectID,
            ProjectName = project.ProjectName,
            ProjectType = project.ProjectType,
            CurrentPhaseCode = project.CurrentPhaseCode ?? "",
            OverallStatus = project.OverallStatus ?? "",
            Team = new ProjectTeamInfo
            {
                ProjectManager = project.PMName,
                HardwareLeader = project.HWName,
                SoftwareLeader = project.SWName,
                DeliveryEngineer = project.DEName
            }
        };

        var phases = await conn.QueryAsync<ProjectPhase>(
            "SELECT * FROM projectphases WHERE ProjectID=@projectId ORDER BY PhaseID",
            new { projectId });

        foreach (var p in phases)
        {
            var item = new PhaseReportItem(
                p.PhaseCode, p.PhaseName, p.PlannedStartDate,
                p.PlannedEndDate, p.ActualEndDate, p.ReviewStatus, p.AdminConfirmed);

            if (p.ReviewStatus == "Passed")
                report.CompletedPhases.Add(item);
            else
                report.PendingPhases.Add(item);
        }

        var totalPhases = phases.Count();
        report.ProgressRate = totalPhases > 0
            ? (report.CompletedPhases.Count / (double)totalPhases) * 100
            : 0;

        var deliverables = await conn.QueryAsync<dynamic>(
            @"SELECT pp.PhaseCode, d.DocName, d.ReviewPassed, d.FilePath
              FROM deliverables d
              JOIN projectphases pp ON d.PhaseID = pp.PhaseID
              WHERE pp.ProjectID = @projectId
              ORDER BY pp.PhaseCode", new { projectId });

        foreach (var d in deliverables)
        {
            // MySQL TINYINT(1) 通过 Dapper dynamic 返回 sbyte/byte，需防御性转换
            bool passed = false;
            try
            {
                var rv = d.ReviewPassed;
                if (rv is bool bv)      passed = bv;
                else if (rv != null)    passed = Convert.ToInt32(rv) != 0;
            }
            catch { passed = false; }

            string icon = passed ? "✅" : "⏳";
            report.SubmittedDeliverables.Add($"[{d.PhaseCode}] {icon} {d.DocName}");
        }

        var issues = await conn.QueryAsync<OpenIssue>(
            "SELECT * FROM open_issues WHERE ProjectID=@projectId", new { projectId });
        var issueList = issues.ToList();
        report.IssueStat = new IssueStatistics
        {
            TotalIssues = issueList.Count,
            OpenCount = issueList.Count(i => i.Status == "Open"),
            InProgressCount = issueList.Count(i => i.Status == "InProgress"),
            ResolvedCount = issueList.Count(i => i.Status == "Resolved"),
            ClosedCount = issueList.Count(i => i.Status == "Closed")
        };

        // 预警诊断
        var now = DateTime.Now;
        foreach (var p in report.PendingPhases)
        {
            if (p.PlanDate.HasValue && now > p.PlanDate.Value)
            {
                var overdueDays = (now - p.PlanDate.Value).Days;
                if (overdueDays > 14)
                    report.IssueWarnings.Add($"🔴 [严重预警] {p.Name} 已超期 {overdueDays} 天！请立即处理！");
                else if (overdueDays > 7)
                    report.IssueWarnings.Add($"🟡 [警示预警] {p.Name} 已超期 {overdueDays} 天，请尽快推进");
                else if (overdueDays > 0)
                    report.IssueWarnings.Add($"🔵 [初步预警] {p.Name} 已超期 {overdueDays} 天");
            }
            else if (p.PlanDate.HasValue && (p.PlanDate.Value - now).TotalDays <= 3 && (p.PlanDate.Value - now).TotalDays >= 0)
            {
                report.IssueWarnings.Add($"⏰ [临期提醒] {p.Name} 即将于 {p.PlanDate.Value:yyyy-MM-dd} 到期");
            }
        }

        if (report.IssueStat.OpenCount > 0)
            report.IssueWarnings.Add($"⚠️ [Issue提醒] 当前有 {report.IssueStat.OpenCount} 个待处理Issue");

        var criticalCount = issueList.Count(i => i.Priority == "Critical" && (i.Status == "Open" || i.Status == "InProgress"));
        if (criticalCount > 0)
            report.IssueWarnings.Add($"🚨 [紧急] 有 {criticalCount} 个Critical级别Issue未解决！");

        return report;
    }

    // ================================================================
    // 2. 甘特图数据
    // ================================================================
    public async Task<GanttChartData> GetGanttDataAsync(string projectId)
    {
        using var conn = dbFactory.CreateConnection();
        var project = await conn.QueryFirstOrDefaultAsync<Project>(
            "SELECT * FROM projects WHERE ProjectID=@projectId", new { projectId });

        var gantt = new GanttChartData
        {
            ProjectID = projectId,
            ProjectName = project?.ProjectName ?? ""
        };

        var phases = await conn.QueryAsync<ProjectPhase>(
            "SELECT * FROM projectphases WHERE ProjectID=@projectId ORDER BY PhaseID",
            new { projectId });

        foreach (var p in phases)
        {
            var ganttPhase = new GanttPhaseItem
            {
                PhaseCode = p.PhaseCode,
                PhaseName = p.PhaseName,
                PlannedStart = p.PlannedStartDate,
                PlannedEnd = p.PlannedEndDate,
                ActualStart = p.ActualStartDate,
                ActualEnd = p.ActualEndDate,
                ReviewStatus = p.ReviewStatus,
                AdminConfirmed = p.AdminConfirmed
            };

            var tasks = await conn.QueryAsync<dynamic>(
                @"SELECT wa.*, u.DisplayName AS UserName
                  FROM work_assignments wa
                  LEFT JOIN users u ON wa.AssignedUserID = u.UserID
                  WHERE wa.PhaseID = @phaseId
                  ORDER BY wa.AssignmentID",
                new { phaseId = p.PhaseID });

            foreach (var t in tasks)
            {
                ganttPhase.Tasks.Add(new GanttTaskItem
                {
                    TaskCode = t.TaskCode,
                    TaskName = t.TaskName,
                    PlannedStart = t.PlannedStart,
                    PlannedEnd = t.PlannedEnd,
                    ActualStart = t.ActualStart,
                    ActualEnd = t.ActualEnd,
                    Status = t.Status,
                    AssignedUser = t.UserName
                });
            }

            gantt.Phases.Add(ganttPhase);
        }

        return gantt;
    }

    // ================================================================
    // 3. 全局仪表盘 - 含交付项目三类分组
    // ================================================================
    public async Task<DashboardSummary> GetDashboardAsync()
    {
        using var conn = dbFactory.CreateConnection();
        var summary = new DashboardSummary();

        var projects = await conn.QueryAsync<dynamic>(
            @"SELECT p.*, u.DisplayName AS PMName
              FROM projects p
              LEFT JOIN users u ON p.ProjectManagerID = u.UserID
              ORDER BY p.ProjectType, p.ProjectID");

        var today = DateTime.Today;

        foreach (var p in projects)
        {
            string pid = p.ProjectID;
            string ptype = p.ProjectType;
            string currentPhase = p.CurrentPhaseCode ?? "PRP";
            string status = p.OverallStatus ?? "Active";
            DateTime? plannedStart = p.PlannedStartDate;

            // 计算完成率
            int passedCount = await conn.QueryFirstAsync<int>(
                "SELECT COUNT(*) FROM projectphases WHERE ProjectID=@pid AND ReviewStatus='Passed'",
                new { pid });
            int totalCount = await conn.QueryFirstAsync<int>(
                "SELECT COUNT(*) FROM projectphases WHERE ProjectID=@pid",
                new { pid });
            int openIssues = await conn.QueryFirstAsync<int>(
                "SELECT COUNT(*) FROM open_issues WHERE ProjectID=@pid AND Status IN ('Open','InProgress')",
                new { pid });

            double rate = totalCount > 0 ? (passedCount / (double)totalCount) * 100 : 0;

            // 判断交付项目子状态
            string deliverySubStatus = "";
            if (ptype == "DL")
            {
                if (status == "Completed")
                {
                    deliverySubStatus = "Completed";
                }
                else if (plannedStart.HasValue && plannedStart.Value.Date > today)
                {
                    // 计划开始时间晚于今日 => 未开始
                    deliverySubStatus = "NotStarted";
                }
                else if (currentPhase == "PRP")
                {
                    // 在PRP阶段：检查是否已有实际开始日期
                    var prpActualStart = await conn.QueryFirstOrDefaultAsync<DateTime?>(
                        "SELECT ActualStartDate FROM projectphases WHERE ProjectID=@pid AND PhaseCode='PRP'",
                        new { pid });
                    if (prpActualStart == null)
                        deliverySubStatus = "NotStarted"; // PRP未开始
                    else
                        deliverySubStatus = "InProgress"; // PRP已开始
                }
                else
                {
                    // 在 HIP~CDP 之间 => 进行中
                    deliverySubStatus = "InProgress";
                }
            }

            var item = new ProjectBriefItem
            {
                ProjectID = pid,
                ProjectName = p.ProjectName,
                ProjectType = ptype,
                CurrentPhaseCode = currentPhase,
                OverallStatus = status,
                DeliverySubStatus = deliverySubStatus,
                ProgressRate = Math.Round(rate, 1),
                OpenIssueCount = openIssues,
                ProjectManagerName = p.PMName,
                PlannedStartDate = plannedStart
            };

            summary.Projects.Add(item);

            if (ptype == "DL")
            {
                summary.DeliveryProjects++;
                switch (deliverySubStatus)
                {
                    case "NotStarted":
                        summary.DlNotStarted.Add(item);
                        summary.DlNotStartedCount++;
                        break;
                    case "InProgress":
                        summary.DlInProgress.Add(item);
                        summary.DlInProgressCount++;
                        break;
                    case "Completed":
                        summary.DlCompleted.Add(item);
                        summary.DlCompletedCount++;
                        break;
                }
            }
            else
            {
                summary.RdProjects++;
                summary.RdProjects_List.Add(item);
            }

            if (status.Contains("Warning")) summary.WarningProjects++;
            else if (status == "Completed") summary.CompletedProjects++;
            else summary.ActiveProjects++;

            summary.TotalOpenIssues += openIssues;
        }

        summary.TotalProjects = projects.Count();
        summary.CriticalIssues = await conn.QueryFirstAsync<int>(
            "SELECT COUNT(*) FROM open_issues WHERE Priority='Critical' AND Status IN ('Open','InProgress')");

        return summary;
    }
}
