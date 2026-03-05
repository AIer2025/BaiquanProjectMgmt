namespace BaiquanProjectMgmt.Models;

// ============================================================
// 实体模型 (Entity Models) - 与数据库表一一对应
// ============================================================

/// <summary>项目主表</summary>
public class Project
{
    public Project() { }
    public string ProjectID { get; set; } = string.Empty;
    public string ProjectName { get; set; } = string.Empty;
    public string ProjectType { get; set; } = string.Empty;
    public int? ProjectManagerID { get; set; }
    public int? HardwareLeaderID { get; set; }
    public int? SoftwareLeaderID { get; set; }
    public int? DeliveryEngineerID { get; set; }
    public string CurrentPhaseCode { get; set; } = string.Empty;
    public string OverallStatus { get; set; } = string.Empty;
    public DateTime? PlannedStartDate { get; set; }
    public DateTime? CreatedAt { get; set; }
    public string? Description { get; set; }
}

/// <summary>项目阶段表</summary>
public class ProjectPhase
{
    public ProjectPhase() { }
    public int PhaseID { get; set; }
    public string ProjectID { get; set; } = string.Empty;
    public string PhaseCode { get; set; } = string.Empty;
    public string PhaseName { get; set; } = string.Empty;
    public DateTime? PlannedStartDate { get; set; }
    public DateTime? PlannedEndDate { get; set; }
    public DateTime? ActualStartDate { get; set; }
    public DateTime? ActualEndDate { get; set; }
    public string ReviewStatus { get; set; } = "Pending";
    public string? ReviewComments { get; set; }
    public bool AdminConfirmed { get; set; }
    public DateTime? AdminConfirmTime { get; set; }
}

/// <summary>成果物上传记录</summary>
public class Deliverable
{
    public Deliverable() { }
    public int DocID { get; set; }
    public int PhaseID { get; set; }
    public string DocName { get; set; } = string.Empty;
    public string? FilePath { get; set; }
    public string? FileFormat { get; set; }
    public decimal? FileSizeMB { get; set; }
    public DateTime? UploadTime { get; set; }
    public int? UploadedByUserID { get; set; }
    public bool IsRequired { get; set; } = true;
    public string UploadStatus { get; set; } = "未上传";
    public string ReviewStatus { get; set; } = "未审核";
    public bool ReviewPassed { get; set; }
    public string? ReviewComment { get; set; }
}

/// <summary>自定义成果物定义 (支持格式/数量/大小限制)</summary>
public class DeliverableDefinition
{
    public DeliverableDefinition() { }
    public int DefID { get; set; }
    public string ProjectID { get; set; } = string.Empty;
    public string PhaseCode { get; set; } = string.Empty;
    public string DocTemplateName { get; set; } = string.Empty;
    public string AllowedFormats { get; set; } = "PDF,WORD";
    public int MinCount { get; set; } = 1;
    public int? MaxCount { get; set; }
    public int? MaxSizeMB { get; set; } = 50;
    public bool IsRequired { get; set; } = true;
    public string? Description { get; set; }
}

/// <summary>Open Issue</summary>
public class OpenIssue
{
    public OpenIssue() { }
    public int IssueID { get; set; }
    public string ProjectID { get; set; } = string.Empty;
    public string PhaseCode { get; set; } = string.Empty;
    public string IssueTitle { get; set; } = string.Empty;
    public string? IssueDescription { get; set; }
    public string Priority { get; set; } = "Medium";
    public string Status { get; set; } = "Open";
    public int? AssignedTo { get; set; }
    public int? CreatedBy { get; set; }
    public DateTime? CreatedAt { get; set; }
    public DateTime? ResolvedAt { get; set; }
    public DateTime? ClosedAt { get; set; }
    public string? Resolution { get; set; }
    public string? AssignedToName { get; set; }
    public string? CreatedByName { get; set; }
}

/// <summary>作业分解 (WBS)</summary>
public class WorkAssignment
{
    public WorkAssignment() { }
    public int AssignmentID { get; set; }
    public int PhaseID { get; set; }
    public string TaskCode { get; set; } = string.Empty;
    public string TaskName { get; set; } = string.Empty;
    public int? AssignedUserID { get; set; }
    public DateTime? PlannedStart { get; set; }
    public DateTime? PlannedEnd { get; set; }
    public DateTime? ActualStart { get; set; }
    public DateTime? ActualEnd { get; set; }
    public string Status { get; set; } = "NotStarted";
    public string? Description { get; set; }
    public string? AssignedUserName { get; set; }
}

/// <summary>操作日志</summary>
public class ProjectLog
{
    public ProjectLog() { }
    public int LogID { get; set; }
    public string ProjectID { get; set; } = string.Empty;
    public string Action { get; set; } = string.Empty;
    public string? Detail { get; set; }
    public int? OperatorID { get; set; }
    public DateTime? CreatedAt { get; set; }
}

/// <summary>用户</summary>
public class User
{
    public User() { }
    public int UserID { get; set; }
    public string Username { get; set; } = string.Empty;
    public string? DisplayName { get; set; }
    public string Role { get; set; } = string.Empty;
    public string? Email { get; set; }
}

// ============================================================
// 请求模型 (Request DTOs)
// ============================================================

public class CreateProjectRequest
{
    public string ProjectID { get; set; } = string.Empty;
    public string ProjectName { get; set; } = string.Empty;
    public string ProjectType { get; set; } = "DL";
    public int ProjectManagerID { get; set; }
    public int? HardwareLeaderID { get; set; }
    public int? SoftwareLeaderID { get; set; }
    public int? DeliveryEngineerID { get; set; }
    public DateTime? PlannedStartDate { get; set; }
    public string? Description { get; set; }
}

public class PhaseScheduleRequest
{
    public string PhaseCode { get; set; } = string.Empty;
    public DateTime PlannedStartDate { get; set; }
    public DateTime PlannedEndDate { get; set; }
}

public class ReviewRequest
{
    public bool IsPassed { get; set; }
    public string? Comments { get; set; }
}

public class AdminConfirmRequest
{
    public bool Confirmed { get; set; }
}

public class CreateIssueRequest
{
    public string ProjectID { get; set; } = string.Empty;
    public string PhaseCode { get; set; } = string.Empty;
    public string IssueTitle { get; set; } = string.Empty;
    public string? IssueDescription { get; set; }
    public string Priority { get; set; } = "Medium";
    public int? AssignedTo { get; set; }
    public int CreatedBy { get; set; } = 1;
}

public class UpdateIssueRequest
{
    public string? Status { get; set; }
    public string? Resolution { get; set; }
    public int? AssignedTo { get; set; }
    public string? Priority { get; set; }
}

public class CreateDeliverableDefRequest
{
    public string ProjectID { get; set; } = string.Empty;
    public string PhaseCode { get; set; } = string.Empty;
    public string DocTemplateName { get; set; } = string.Empty;
    public string AllowedFormats { get; set; } = "PDF,WORD";
    public int MinCount { get; set; } = 1;
    public int? MaxCount { get; set; }
    public int? MaxSizeMB { get; set; } = 50;
    public bool IsRequired { get; set; } = true;
    public string? Description { get; set; }
}

public class UpdateDeliverableDefRequest
{
    public string? DocTemplateName { get; set; }
    public string? AllowedFormats { get; set; }
    public int? MinCount { get; set; }
    public int? MaxCount { get; set; }
    public int? MaxSizeMB { get; set; }
    public bool? IsRequired { get; set; }
    public string? Description { get; set; }
}

public class CreateWorkAssignmentRequest
{
    public int PhaseID { get; set; }
    public string TaskCode { get; set; } = string.Empty;
    public string TaskName { get; set; } = string.Empty;
    public int? AssignedUserID { get; set; }
    public DateTime? PlannedStart { get; set; }
    public DateTime? PlannedEnd { get; set; }
    public string? Description { get; set; }
}

public class UpdateProjectMembersRequest
{
    public int? HardwareLeaderID { get; set; }
    public int? SoftwareLeaderID { get; set; }
    public int? DeliveryEngineerID { get; set; }
}
