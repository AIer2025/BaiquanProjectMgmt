namespace BaiquanProjectMgmt.Models;

// ============================================================
// 报表视图模型 (Report View Models)
// ============================================================

/// <summary>项目统计汇报</summary>
public class ProjectStatisticsReport
{
    public string ProjectID { get; set; } = "";
    public string ProjectName { get; set; } = "";
    public string ProjectType { get; set; } = "";
    public string CurrentPhaseCode { get; set; } = "";
    public string OverallStatus { get; set; } = "";
    public double ProgressRate { get; set; }
    public List<PhaseReportItem> CompletedPhases { get; set; } = [];
    public List<PhaseReportItem> PendingPhases { get; set; } = [];
    public List<string> SubmittedDeliverables { get; set; } = [];
    public List<string> IssueWarnings { get; set; } = [];
    public ProjectTeamInfo? Team { get; set; }
    public IssueStatistics? IssueStat { get; set; }
}

public record PhaseReportItem(
    string Code,
    string Name,
    DateTime? PlannedStart,
    DateTime? PlanDate,
    DateTime? ActualEnd,
    string Status,
    bool AdminConfirmed
);

public class ProjectTeamInfo
{
    public string? ProjectManager { get; set; }
    public string? HardwareLeader { get; set; }
    public string? SoftwareLeader { get; set; }
    public string? DeliveryEngineer { get; set; }
}

public class IssueStatistics
{
    public int TotalIssues { get; set; }
    public int OpenCount { get; set; }
    public int InProgressCount { get; set; }
    public int ResolvedCount { get; set; }
    public int ClosedCount { get; set; }
}

/// <summary>甘特图数据</summary>
public class GanttChartData
{
    public string ProjectID { get; set; } = "";
    public string ProjectName { get; set; } = "";
    public List<GanttPhaseItem> Phases { get; set; } = [];
}

public class GanttPhaseItem
{
    public string PhaseCode { get; set; } = "";
    public string PhaseName { get; set; } = "";
    public DateTime? PlannedStart { get; set; }
    public DateTime? PlannedEnd { get; set; }
    public DateTime? ActualStart { get; set; }
    public DateTime? ActualEnd { get; set; }
    public string ReviewStatus { get; set; } = "Pending";
    public bool AdminConfirmed { get; set; }
    public List<GanttTaskItem> Tasks { get; set; } = [];
}

public class GanttTaskItem
{
    public string TaskCode { get; set; } = "";
    public string TaskName { get; set; } = "";
    public DateTime? PlannedStart { get; set; }
    public DateTime? PlannedEnd { get; set; }
    public DateTime? ActualStart { get; set; }
    public DateTime? ActualEnd { get; set; }
    public string Status { get; set; } = "NotStarted";
    public string? AssignedUser { get; set; }
}

/// <summary>全局仪表盘 - 含交付项目三类分组</summary>
public class DashboardSummary
{
    public int TotalProjects { get; set; }
    public int ActiveProjects { get; set; }
    public int WarningProjects { get; set; }
    public int CompletedProjects { get; set; }
    public int DeliveryProjects { get; set; }
    public int RdProjects { get; set; }
    /// <summary>未开始交付项目数量</summary>
    public int DlNotStartedCount { get; set; }
    /// <summary>进行中交付项目数量</summary>
    public int DlInProgressCount { get; set; }
    /// <summary>已完成交付项目数量</summary>
    public int DlCompletedCount { get; set; }
    public int TotalOpenIssues { get; set; }
    public int CriticalIssues { get; set; }
    public List<ProjectBriefItem> Projects { get; set; } = [];
    /// <summary>未开始交付项目列表</summary>
    public List<ProjectBriefItem> DlNotStarted { get; set; } = [];
    /// <summary>进行中交付项目列表</summary>
    public List<ProjectBriefItem> DlInProgress { get; set; } = [];
    /// <summary>已完成交付项目列表</summary>
    public List<ProjectBriefItem> DlCompleted { get; set; } = [];
    /// <summary>研发项目列表</summary>
    public List<ProjectBriefItem> RdProjects_List { get; set; } = [];
}

public class ProjectBriefItem
{
    public string ProjectID { get; set; } = "";
    public string ProjectName { get; set; } = "";
    public string ProjectType { get; set; } = "";
    public string CurrentPhaseCode { get; set; } = "";
    public string OverallStatus { get; set; } = "";
    /// <summary>
    /// 交付项目子状态: NotStarted / InProgress / Completed
    /// 未开始=PRP阶段且PlannedStartDate>今日 或 尚未进入PRP
    /// 进行中=已进入PRP~FVP阶段
    /// 已完成=CDP已通过且AdminConfirmed
    /// </summary>
    public string DeliverySubStatus { get; set; } = "";
    public double ProgressRate { get; set; }
    public int OpenIssueCount { get; set; }
    public string? ProjectManagerName { get; set; }
    public DateTime? PlannedStartDate { get; set; }
}
