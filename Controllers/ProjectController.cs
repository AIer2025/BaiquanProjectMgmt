using Microsoft.AspNetCore.Mvc;
using Dapper;
using BaiquanProjectMgmt.Data;
using BaiquanProjectMgmt.Models;
using BaiquanProjectMgmt.Services;

namespace BaiquanProjectMgmt.Controllers;

/// <summary>
/// 项目管理核心控制器 V2.1
/// 涵盖: 项目CRUD、交付项目三类分组、研发项目阶段支持、
///       阶段管理、评审流程、管理员确认、成果物(含格式/大小校验)、作业分解
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class ProjectController(DbConnectionFactory dbFactory, IWebHostEnvironment env, AnalysisService analysisService) : ControllerBase
{
    // 交付项目8阶段代码顺序
    private static readonly string[] DlPhaseOrder = ["PRP", "HIP", "ICP", "SDP", "ODP", "MVP", "FVP", "CDP"];
    private static readonly Dictionary<string, string> DlPhaseNames = new()
    {
        ["PRP"] = "方案设计(PRP)", ["HIP"] = "硬件集成(HIP)", ["ICP"] = "工控封装(ICP)",
        ["SDP"] = "单平台调试(SDP)", ["ODP"] = "联机调试(ODP)", ["MVP"] = "带料验证(MVP)",
        ["FVP"] = "出厂验证(FVP)", ["CDP"] = "现场交付(CDP)"
    };

    // 研发项目6阶段代码顺序
    private static readonly string[] RdPhaseOrder = ["AIP", "PCP", "UTP", "ITP", "SHP", "PDP"];
    private static readonly Dictionary<string, string> RdPhaseNames = new()
    {
        ["AIP"] = "项目立项(AIP)", ["PCP"] = "项目编码(PCP)", ["UTP"] = "单体测试(UTP)",
        ["ITP"] = "集成测试(ITP)", ["SHP"] = "软硬件结合测试(SHP)", ["PDP"] = "项目交付(PDP)"
    };

    // ==================== 仪表盘 ====================

    /// <summary>全局仪表盘数据（含交付项目三类分组）</summary>
    [HttpGet("dashboard")]
    public async Task<IActionResult> GetDashboard()
    {
        var dash = await analysisService.GetDashboardAsync();
        return Ok(dash);
    }

    // ==================== 项目列表 ====================

    /// <summary>获取所有项目（可按type筛选: RD/DL）</summary>
    [HttpGet("list")]
    public async Task<IActionResult> GetProjects([FromQuery] string? type = null)
    {
        using var conn = dbFactory.CreateConnection();
        var sql = @"SELECT p.*, u.DisplayName AS ProjectManagerName
                    FROM projects p LEFT JOIN users u ON p.ProjectManagerID = u.UserID";
        if (!string.IsNullOrEmpty(type)) sql += " WHERE p.ProjectType = @type";
        sql += " ORDER BY p.ProjectID";
        return Ok(await conn.QueryAsync<dynamic>(sql, new { type }));
    }

    /// <summary>
    /// 获取交付项目按子状态分组列表
    /// subStatus: NotStarted / InProgress / Completed
    /// </summary>
    [HttpGet("delivery-projects")]
    public async Task<IActionResult> GetDeliveryProjects([FromQuery] string? subStatus = null)
    {
        var dash = await analysisService.GetDashboardAsync();
        if (string.IsNullOrEmpty(subStatus))
        {
            return Ok(new
            {
                NotStarted = dash.DlNotStarted,
                InProgress = dash.DlInProgress,
                Completed = dash.DlCompleted,
                NotStartedCount = dash.DlNotStartedCount,
                InProgressCount = dash.DlInProgressCount,
                CompletedCount = dash.DlCompletedCount
            });
        }

        var result = subStatus switch
        {
            "NotStarted" => dash.DlNotStarted,
            "InProgress" => dash.DlInProgress,
            "Completed" => dash.DlCompleted,
            _ => dash.Projects.Where(x => x.ProjectType == "DL").ToList()
        };
        return Ok(result);
    }

    /// <summary>获取所有研发项目</summary>
    [HttpGet("rd-projects")]
    public async Task<IActionResult> GetRdProjects()
    {
        using var conn = dbFactory.CreateConnection();
        const string sql = @"SELECT p.ProjectID, p.ProjectName, p.CurrentPhaseCode, p.OverallStatus,
                                    u.DisplayName AS ProjectManagerName
                             FROM projects p LEFT JOIN users u ON p.ProjectManagerID = u.UserID
                             WHERE p.ProjectType = 'RD' ORDER BY p.ProjectID";
        return Ok(await conn.QueryAsync<dynamic>(sql));
    }

    /// <summary>获取项目详情（含团队信息）</summary>
    [HttpGet("{projectId}")]
    public async Task<IActionResult> GetProject(string projectId)
    {
        using var conn = dbFactory.CreateConnection();
        const string sql = @"SELECT p.*,
                                pm.DisplayName AS ProjectManagerName,
                                hw.DisplayName AS HardwareLeaderName,
                                sw.DisplayName AS SoftwareLeaderName,
                                de.DisplayName AS DeliveryEngineerName
                             FROM projects p
                             LEFT JOIN users pm ON p.ProjectManagerID = pm.UserID
                             LEFT JOIN users hw ON p.HardwareLeaderID = hw.UserID
                             LEFT JOIN users sw ON p.SoftwareLeaderID = sw.UserID
                             LEFT JOIN users de ON p.DeliveryEngineerID = de.UserID
                             WHERE p.ProjectID = @projectId";
        var project = await conn.QueryFirstOrDefaultAsync<dynamic>(sql, new { projectId });
        if (project == null) return NotFound(new { Message = "项目不存在" });
        return Ok(project);
    }

    // ==================== 项目创建 ====================

    /// <summary>创建新项目（自动按项目类型初始化阶段）</summary>
    [HttpPost("create")]
    public async Task<IActionResult> CreateProject([FromBody] CreateProjectRequest req)
    {
        using var conn = dbFactory.CreateConnection();
        var exists = await conn.QueryFirstOrDefaultAsync<int>(
            "SELECT COUNT(*) FROM projects WHERE ProjectID=@ProjectID", new { req.ProjectID });
        if (exists > 0) return BadRequest(new { Message = "项目编号已存在" });

        const string sql = @"INSERT INTO projects
            (ProjectID, ProjectName, ProjectType, ProjectManagerID,
             HardwareLeaderID, SoftwareLeaderID, DeliveryEngineerID,
             CurrentPhaseCode, OverallStatus, PlannedStartDate, Description)
            VALUES (@ProjectID, @ProjectName, @ProjectType, @ProjectManagerID,
             @HardwareLeaderID, @SoftwareLeaderID, @DeliveryEngineerID,
             @FirstPhase, 'Active', @PlannedStartDate, @Description)";

        string firstPhase = req.ProjectType == "RD" ? "AIP" : "PRP";
        await conn.ExecuteAsync(sql, new
        {
            req.ProjectID, req.ProjectName, req.ProjectType, req.ProjectManagerID,
            req.HardwareLeaderID, req.SoftwareLeaderID, req.DeliveryEngineerID,
            FirstPhase = firstPhase, req.PlannedStartDate, req.Description
        });

        // 自动创建阶段记录
        if (req.ProjectType == "DL")
        {
            foreach (var code in DlPhaseOrder)
                await conn.ExecuteAsync(
                    "INSERT INTO projectphases (ProjectID, PhaseCode, PhaseName) VALUES (@pid, @code, @name)",
                    new { pid = req.ProjectID, code, name = DlPhaseNames[code] });
        }
        else if (req.ProjectType == "RD")
        {
            foreach (var code in RdPhaseOrder)
                await conn.ExecuteAsync(
                    "INSERT INTO projectphases (ProjectID, PhaseCode, PhaseName) VALUES (@pid, @code, @name)",
                    new { pid = req.ProjectID, code, name = RdPhaseNames[code] });
        }

        await WriteLog(conn, req.ProjectID, "PROJECT_CREATED", $"项目【{req.ProjectName}】创建成功", 1);
        return Ok(new { Message = "项目创建成功", ProjectID = req.ProjectID });
    }

    /// <summary>更新项目团队成员</summary>
    [HttpPut("{projectId}/members")]
    public async Task<IActionResult> UpdateMembers(string projectId, [FromBody] UpdateProjectMembersRequest req)
    {
        using var conn = dbFactory.CreateConnection();
        await conn.ExecuteAsync(
            @"UPDATE projects SET HardwareLeaderID=@HardwareLeaderID,
              SoftwareLeaderID=@SoftwareLeaderID, DeliveryEngineerID=@DeliveryEngineerID
              WHERE ProjectID=@projectId",
            new { req.HardwareLeaderID, req.SoftwareLeaderID, req.DeliveryEngineerID, projectId });
        return Ok(new { Message = "团队成员已更新" });
    }

    // ==================== 阶段管理 ====================

    /// <summary>获取项目所有阶段</summary>
    [HttpGet("{projectId}/phases")]
    public async Task<IActionResult> GetPhases(string projectId)
    {
        using var conn = dbFactory.CreateConnection();
        var phases = await conn.QueryAsync<ProjectPhase>(
            "SELECT * FROM projectphases WHERE ProjectID=@projectId ORDER BY PhaseID",
            new { projectId });
        return Ok(phases);
    }

    /// <summary>
    /// 批量设置阶段计划时间，并校验时间段合理性：
    /// 1. 每个阶段 PlannedStartDate < PlannedEndDate
    /// 2. 后一阶段 PlannedStartDate >= 前一阶段 PlannedEndDate
    /// </summary>
    [HttpPost("{projectId}/phases/schedule")]
    public async Task<IActionResult> SetPhaseSchedule(string projectId, [FromBody] List<PhaseScheduleRequest> schedules)
    {
        // 校验时间合理性
        for (int i = 0; i < schedules.Count; i++)
        {
            var s = schedules[i];
            if (s.PlannedStartDate >= s.PlannedEndDate)
                return BadRequest(new { Message = $"阶段 {s.PhaseCode}: 计划开始时间必须早于结束时间" });
            if (i > 0 && s.PlannedStartDate < schedules[i - 1].PlannedEndDate)
                return BadRequest(new { Message = $"阶段 {s.PhaseCode}: 计划开始时间不能早于前一阶段结束时间({schedules[i-1].PhaseCode})" });
        }

        using var conn = dbFactory.CreateConnection();
        foreach (var s in schedules)
        {
            await conn.ExecuteAsync(
                @"UPDATE projectphases SET PlannedStartDate=@start, PlannedEndDate=@end
                  WHERE ProjectID=@pid AND PhaseCode=@code",
                new { start = s.PlannedStartDate, end = s.PlannedEndDate, pid = projectId, code = s.PhaseCode });
        }
        await WriteLog(conn, projectId, "SCHEDULE_UPDATED", "阶段计划时间已更新", 1);
        return Ok(new { Message = "阶段计划时间已更新，时间段校验通过" });
    }

    // ==================== 阶段评审 ====================

    /// <summary>提交阶段评审结果（需先检查必需成果物是否齐备）</summary>
    [HttpPost("{projectId}/review/{phaseCode}")]
    public async Task<IActionResult> ExecuteReview(string projectId, string phaseCode, [FromBody] ReviewRequest req)
    {
        using var conn = dbFactory.CreateConnection();

        // 获取阶段顺序（区分RD/DL）
        var projectType = await conn.QueryFirstOrDefaultAsync<string>(
            "SELECT ProjectType FROM projects WHERE ProjectID=@projectId", new { projectId });
        var phaseOrder = projectType == "RD" ? RdPhaseOrder : DlPhaseOrder;

        var status = req.IsPassed ? "Passed" : "Failed";

        // 检查前置阶段
        var phaseIdx = Array.IndexOf(phaseOrder, phaseCode);
        if (phaseIdx > 0)
        {
            var prevCode = phaseOrder[phaseIdx - 1];
            var prevPhase = await conn.QueryFirstOrDefaultAsync<ProjectPhase>(
                "SELECT * FROM projectphases WHERE ProjectID=@projectId AND PhaseCode=@prevCode",
                new { projectId, prevCode });
            if (prevPhase == null || prevPhase.ReviewStatus != "Passed" || !prevPhase.AdminConfirmed)
                return BadRequest(new { Message = $"前置阶段 {prevCode} 尚未通过评审或未经管理员确认" });
        }

        var phase = await conn.QueryFirstOrDefaultAsync<ProjectPhase>(
            "SELECT * FROM projectphases WHERE ProjectID=@projectId AND PhaseCode=@phaseCode",
            new { projectId, phaseCode });
        if (phase == null) return NotFound(new { Message = "阶段不存在" });

        // 检查必需成果物
        if (req.IsPassed)
        {
            var requiredDefs = await conn.QueryAsync<DeliverableDefinition>(
                "SELECT * FROM deliverable_definitions WHERE ProjectID=@projectId AND PhaseCode=@phaseCode AND IsRequired=1",
                new { projectId, phaseCode });
            var uploadedDocs = await conn.QueryAsync<Deliverable>(
                "SELECT * FROM deliverables WHERE PhaseID=@phaseId AND UploadStatus='已上传'",
                new { phaseId = phase.PhaseID });

            var missingDocs = requiredDefs
                .Where(d => !uploadedDocs.Any(u => u.DocName == d.DocTemplateName))
                .ToList();

            if (missingDocs.Any())
            {
                var missing = string.Join(", ", missingDocs.Select(d => d.DocTemplateName));
                return BadRequest(new { Message = $"以下必需成果物尚未上传: {missing}" });
            }
        }

        await conn.ExecuteAsync(
            @"UPDATE projectphases SET ReviewStatus=@status,
              ActualEndDate = CASE WHEN @isPassed = 1 THEN CURDATE() ELSE ActualEndDate END,
              ReviewComments=@comments
              WHERE ProjectID=@projectId AND PhaseCode=@phaseCode",
            new { status, isPassed = req.IsPassed ? 1 : 0, comments = req.Comments, projectId, phaseCode });

        if (!req.IsPassed) await UpdateWarningLevel(conn, projectId);

        await WriteLog(conn, projectId,
            req.IsPassed ? "PHASE_REVIEW_PASSED" : "PHASE_REVIEW_FAILED",
            $"{phaseCode}阶段评审{(req.IsPassed ? "通过" : "不通过")}: {req.Comments}", 1);

        return Ok(new { Message = $"阶段 {phaseCode} 评审已提交: {status}" });
    }

    // ==================== 管理员确认 ====================

    /// <summary>管理员确认阶段通过，推进项目到下一阶段</summary>
    [HttpPost("{projectId}/admin-confirm/{phaseCode}")]
    public async Task<IActionResult> AdminConfirmPhase(string projectId, string phaseCode,
        [FromBody] AdminConfirmRequest req)
    {
        using var conn = dbFactory.CreateConnection();

        var projectType = await conn.QueryFirstOrDefaultAsync<string>(
            "SELECT ProjectType FROM projects WHERE ProjectID=@projectId", new { projectId });
        var phaseOrder = projectType == "RD" ? RdPhaseOrder : DlPhaseOrder;

        var phase = await conn.QueryFirstOrDefaultAsync<ProjectPhase>(
            "SELECT * FROM projectphases WHERE ProjectID=@projectId AND PhaseCode=@phaseCode",
            new { projectId, phaseCode });

        if (phase == null) return NotFound(new { Message = "阶段不存在" });
        if (phase.ReviewStatus != "Passed")
            return BadRequest(new { Message = "该阶段尚未通过评审，无法确认" });

        await conn.ExecuteAsync(
            @"UPDATE projectphases SET AdminConfirmed=@confirmed, AdminConfirmTime=NOW()
              WHERE ProjectID=@projectId AND PhaseCode=@phaseCode",
            new { confirmed = req.Confirmed, projectId, phaseCode });

        if (req.Confirmed)
        {
            var phaseIdx = Array.IndexOf(phaseOrder, phaseCode);
            if (phaseIdx < phaseOrder.Length - 1)
            {
                var nextCode = phaseOrder[phaseIdx + 1];
                await conn.ExecuteAsync(
                    "UPDATE projects SET CurrentPhaseCode=@nextCode WHERE ProjectID=@projectId",
                    new { nextCode, projectId });
                await conn.ExecuteAsync(
                    @"UPDATE projectphases SET ActualStartDate=CURDATE()
                      WHERE ProjectID=@projectId AND PhaseCode=@nextCode AND ActualStartDate IS NULL",
                    new { projectId, nextCode });
            }
            else
            {
                // 最后阶段确认 => 项目完成
                await conn.ExecuteAsync(
                    "UPDATE projects SET OverallStatus='Completed' WHERE ProjectID=@projectId",
                    new { projectId });
            }
        }

        await WriteLog(conn, projectId, "ADMIN_CONFIRMED",
            $"{phaseCode}阶段管理员{(req.Confirmed ? "确认通过" : "驳回")}", 1);

        return Ok(new { Message = "管理员确认完成" });
    }

    // ==================== 成果物管理 ====================

    /// <summary>获取阶段成果物定义与上传状态</summary>
    [HttpGet("{projectId}/deliverables/{phaseCode}")]
    public async Task<IActionResult> GetDeliverables(string projectId, string phaseCode)
    {
        using var conn = dbFactory.CreateConnection();
        var phase = await conn.QueryFirstOrDefaultAsync<ProjectPhase>(
            "SELECT * FROM projectphases WHERE ProjectID=@projectId AND PhaseCode=@phaseCode",
            new { projectId, phaseCode });
        if (phase == null) return NotFound(new { Message = "阶段不存在" });

        var definitions = await conn.QueryAsync<DeliverableDefinition>(
            "SELECT * FROM deliverable_definitions WHERE ProjectID=@projectId AND PhaseCode=@phaseCode ORDER BY DefID",
            new { projectId, phaseCode });
        var uploaded = await conn.QueryAsync<Deliverable>(
            "SELECT * FROM deliverables WHERE PhaseID=@phaseId ORDER BY UploadTime DESC",
            new { phaseId = phase.PhaseID });

        return Ok(new { Definitions = definitions, Uploaded = uploaded, PhaseID = phase.PhaseID });
    }

    /// <summary>
    /// 上传成果物文件（校验文件格式与大小）
    /// </summary>
    [HttpPost("{projectId}/deliverables/{phaseCode}/upload")]
    public async Task<IActionResult> UploadDeliverable(string projectId, string phaseCode,
        [FromForm] string docName, [FromForm] IFormFile file)
    {
        using var conn = dbFactory.CreateConnection();
        var phase = await conn.QueryFirstOrDefaultAsync<ProjectPhase>(
            "SELECT * FROM projectphases WHERE ProjectID=@projectId AND PhaseCode=@phaseCode",
            new { projectId, phaseCode });
        if (phase == null) return NotFound(new { Message = "阶段不存在" });

        // 获取成果物定义（校验格式与大小）
        var def = await conn.QueryFirstOrDefaultAsync<DeliverableDefinition>(
            "SELECT * FROM deliverable_definitions WHERE ProjectID=@projectId AND PhaseCode=@phaseCode AND DocTemplateName=@docName",
            new { projectId, phaseCode, docName });

        if (def != null)
        {
            // 校验文件扩展名
            var ext = Path.GetExtension(file.FileName).TrimStart('.').ToUpperInvariant();
            var extMap = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
            {
                ["PDF"] = "PDF", ["DOC"] = "WORD", ["DOCX"] = "WORD",
                ["XLS"] = "Excel", ["XLSX"] = "Excel",
                ["MD"] = "MD", ["ZIP"] = "Zip", ["TXT"] = "TXT"
            };
            if (extMap.TryGetValue(ext, out var formatType))
            {
                var allowed = def.AllowedFormats.Split(',', StringSplitOptions.RemoveEmptyEntries)
                                 .Select(f => f.Trim().ToUpperInvariant()).ToList();
                if (!allowed.Contains(formatType.ToUpperInvariant()))
                    return BadRequest(new { Message = $"文件格式 {ext} 不符合要求，允许格式: {def.AllowedFormats}" });
            }

            // 校验文件大小
            if (def.MaxSizeMB.HasValue)
            {
                var sizeMB = file.Length / (1024.0 * 1024.0);
                if (sizeMB > def.MaxSizeMB.Value)
                    return BadRequest(new { Message = $"文件大小 {sizeMB:F1}MB 超过限制 {def.MaxSizeMB}MB" });
            }

            // 校验数量上限
            if (def.MaxCount.HasValue)
            {
                var existingCount = await conn.QueryFirstAsync<int>(
                    "SELECT COUNT(*) FROM deliverables WHERE PhaseID=@phaseId AND DocName=@docName",
                    new { phaseId = phase.PhaseID, docName });
                if (existingCount >= def.MaxCount.Value)
                    return BadRequest(new { Message = $"成果物 [{docName}] 上传数量已达上限 {def.MaxCount}" });
            }
        }

        // 保存文件
        var uploadDir = Path.Combine(env.WebRootPath, "uploads", projectId);
        Directory.CreateDirectory(uploadDir);
        var ext2 = Path.GetExtension(file.FileName);
        var fileName = $"{phaseCode}_{DateTime.Now:yyyyMMddHHmmss}_{Path.GetFileNameWithoutExtension(file.FileName)}{ext2}";
        var filePath = Path.Combine(uploadDir, fileName);

        using (var stream = new FileStream(filePath, FileMode.Create))
            await file.CopyToAsync(stream);

        var relativePath = $"/uploads/{projectId}/{fileName}";
        var fileSizeMB = (decimal)(file.Length / (1024.0 * 1024.0));
        var fileExt = Path.GetExtension(file.FileName).TrimStart('.').ToUpperInvariant();

        await conn.ExecuteAsync(
            @"INSERT INTO deliverables (PhaseID, DocName, FilePath, FileFormat, FileSizeMB, UploadedByUserID, IsRequired, UploadStatus, ReviewStatus)
              VALUES (@phaseId, @docName, @path, @fmt, @size, 1, 1, '已上传', '未审核')",
            new { phaseId = phase.PhaseID, docName, path = relativePath, fmt = fileExt, size = fileSizeMB });

        await WriteLog(conn, projectId, "DELIVERABLE_UPLOADED", $"上传成果物: [{phaseCode}] {docName} ({fileSizeMB:F1}MB)", 1);
        return Ok(new { Message = "成果物上传成功", FilePath = relativePath, FileSizeMB = fileSizeMB });
    }

    /// <summary>审核成果物（Administrator操作）</summary>
    [HttpPost("deliverables/{docId}/review")]
    public async Task<IActionResult> ReviewDeliverable(int docId, [FromBody] ReviewRequest req)
    {
        using var conn = dbFactory.CreateConnection();
        await conn.ExecuteAsync(
            @"UPDATE deliverables SET ReviewPassed=@passed, ReviewComment=@comment,
              ReviewStatus=@reviewStatus WHERE DocID=@docId",
            new { passed = req.IsPassed, comment = req.Comments,
                  reviewStatus = req.IsPassed ? "已审核" : "未审核", docId });
        return Ok(new { Message = "成果物审核完成" });
    }

    // ==================== 成果物定义管理 ====================

    /// <summary>获取项目所有成果物定义</summary>
    [HttpGet("{projectId}/deliverable-defs")]
    public async Task<IActionResult> GetDeliverableDefs(string projectId)
    {
        using var conn = dbFactory.CreateConnection();
        var defs = await conn.QueryAsync<DeliverableDefinition>(
            "SELECT * FROM deliverable_definitions WHERE ProjectID=@projectId ORDER BY PhaseCode, DefID",
            new { projectId });
        return Ok(defs);
    }

    /// <summary>添加成果物定义（含格式/数量/大小限制）</summary>
    [HttpPost("deliverable-defs")]
    public async Task<IActionResult> AddDeliverableDef([FromBody] CreateDeliverableDefRequest req)
    {
        using var conn = dbFactory.CreateConnection();
        await conn.ExecuteAsync(
            @"INSERT INTO deliverable_definitions
              (ProjectID, PhaseCode, DocTemplateName, AllowedFormats, MinCount, MaxCount, MaxSizeMB, IsRequired, Description)
              VALUES (@ProjectID, @PhaseCode, @DocTemplateName, @AllowedFormats, @MinCount, @MaxCount, @MaxSizeMB, @IsRequired, @Description)",
            req);
        return Ok(new { Message = "成果物定义添加成功" });
    }

    /// <summary>修改成果物定义</summary>
    [HttpPut("deliverable-defs/{defId}")]
    public async Task<IActionResult> UpdateDeliverableDef(int defId, [FromBody] UpdateDeliverableDefRequest req)
    {
        using var conn = dbFactory.CreateConnection();
        var sets = new List<string>();
        if (req.DocTemplateName != null) sets.Add("DocTemplateName=@DocTemplateName");
        if (req.AllowedFormats != null) sets.Add("AllowedFormats=@AllowedFormats");
        if (req.MinCount != null) sets.Add("MinCount=@MinCount");
        if (req.MaxCount != null) sets.Add("MaxCount=@MaxCount");
        if (req.MaxSizeMB != null) sets.Add("MaxSizeMB=@MaxSizeMB");
        if (req.IsRequired != null) sets.Add("IsRequired=@IsRequired");
        if (req.Description != null) sets.Add("Description=@Description");
        if (sets.Count == 0) return BadRequest(new { Message = "无更新内容" });

        var sql = $"UPDATE deliverable_definitions SET {string.Join(", ", sets)} WHERE DefID=@defId";
        await conn.ExecuteAsync(sql, new
        {
            req.DocTemplateName, req.AllowedFormats, req.MinCount, req.MaxCount,
            req.MaxSizeMB, req.IsRequired, req.Description, defId
        });
        return Ok(new { Message = "成果物定义已更新" });
    }

    /// <summary>删除成果物定义</summary>
    [HttpDelete("deliverable-defs/{defId}")]
    public async Task<IActionResult> DeleteDeliverableDef(int defId)
    {
        using var conn = dbFactory.CreateConnection();
        await conn.ExecuteAsync("DELETE FROM deliverable_definitions WHERE DefID=@defId", new { defId });
        return Ok(new { Message = "已删除" });
    }

    /// <summary>为交付项目批量初始化标准成果物定义模板（14项）</summary>
    [HttpPost("{projectId}/init-deliverable-defs")]
    public async Task<IActionResult> InitDeliverableDefs(string projectId)
    {
        using var conn = dbFactory.CreateConnection();
        var templates = new (string code, string name, string formats, int? maxSize, string desc)[]
        {
            ("PRP","URD(User Requirement Document)文档","PDF,WORD",50,"用户需求规格说明书"),
            ("PRP","硬件BOM表","Excel",20,"硬件物料清单"),
            ("HIP","上电硬件动作确认表","Excel,PDF",20,"硬件上电后各动作确认"),
            ("HIP","点位校对表","Excel",20,"PLC点位与硬件实际对照"),
            ("ICP","PLC程序测试报告","PDF,WORD",50,"PLC程序调试完成测试报告"),
            ("SDP","模块/平台测试报告","PDF,WORD",50,"单平台模块级验证报告"),
            ("ODP","联机调试实验报告","PDF,WORD",50,"全流程空跑调试报告"),
            ("MVP","带料验证测试报告","PDF,WORD",50,"实际样品测试报告"),
            ("FVP","系统设置安装程序包","Zip",500,"CI-CD-SetupFactory打包"),
            ("FVP","用户操作手册","PDF,WORD",50,"系统操作说明文档"),
            ("CDP","现场安装调试手顺","PDF,WORD",50,"安装步骤说明"),
            ("CDP","用户培训计划","PDF,WORD,Excel",20,"培训日程安排"),
            ("CDP","用户培训文档","PDF,WORD",100,"培训教材"),
            ("CDP","用户验收报告","PDF,WORD",20,"最终验收签字报告")
        };

        foreach (var t in templates)
        {
            var exists = await conn.QueryFirstAsync<int>(
                @"SELECT COUNT(*) FROM deliverable_definitions
                  WHERE ProjectID=@projectId AND PhaseCode=@code AND DocTemplateName=@name",
                new { projectId, code = t.code, name = t.name });
            if (exists == 0)
            {
                await conn.ExecuteAsync(
                    @"INSERT INTO deliverable_definitions
                      (ProjectID, PhaseCode, DocTemplateName, AllowedFormats, MinCount, MaxCount, MaxSizeMB, IsRequired, Description)
                      VALUES (@projectId, @code, @name, @formats, 1, NULL, @maxSize, 1, @desc)",
                    new { projectId, code = t.code, name = t.name, formats = t.formats, maxSize = t.maxSize, desc = t.desc });
            }
        }
        return Ok(new { Message = $"已为项目 {projectId} 初始化标准成果物定义模板(14项)" });
    }

    /// <summary>为研发项目批量初始化标准成果物定义模板</summary>
    [HttpPost("{projectId}/init-rd-deliverable-defs")]
    public async Task<IActionResult> InitRdDeliverableDefs(string projectId)
    {
        using var conn = dbFactory.CreateConnection();
        var templates = new (string code, string name, string formats, int? maxSize, string desc)[]
        {
            ("AIP","项目立项申请书","PDF,WORD",20,"项目立项申请及批准文件"),
            ("AIP","项目章程","PDF,WORD",20,"项目范围、目标、资源定义"),
            ("PCP","软件设计文档(SDD)","PDF,WORD,MD",50,"软件架构与详细设计说明"),
            ("PCP","源代码包","Zip",500,"完整源代码压缩包"),
            ("UTP","单体测试报告","PDF,WORD,Excel",50,"各模块单元测试结果报告"),
            ("ITP","集成测试报告","PDF,WORD",50,"系统集成测试报告"),
            ("SHP","软硬件联调测试报告","PDF,WORD",50,"软件与硬件结合测试报告"),
            ("PDP","用户操作手册","PDF,WORD",100,"系统用户操作指南"),
            ("PDP","安装部署包","Zip",500,"软件安装包及部署说明")
        };

        foreach (var t in templates)
        {
            var exists = await conn.QueryFirstAsync<int>(
                @"SELECT COUNT(*) FROM deliverable_definitions
                  WHERE ProjectID=@projectId AND PhaseCode=@code AND DocTemplateName=@name",
                new { projectId, code = t.code, name = t.name });
            if (exists == 0)
            {
                await conn.ExecuteAsync(
                    @"INSERT INTO deliverable_definitions
                      (ProjectID, PhaseCode, DocTemplateName, AllowedFormats, MinCount, MaxCount, MaxSizeMB, IsRequired, Description)
                      VALUES (@projectId, @code, @name, @formats, 1, NULL, @maxSize, 1, @desc)",
                    new { projectId, code = t.code, name = t.name, formats = t.formats, maxSize = t.maxSize, desc = t.desc });
            }
        }
        return Ok(new { Message = $"已为研发项目 {projectId} 初始化标准成果物定义模板(9项)" });
    }

    // ==================== 作业分解 (WBS) ====================

    /// <summary>获取阶段作业分解</summary>
    [HttpGet("{projectId}/assignments/{phaseCode}")]
    public async Task<IActionResult> GetAssignments(string projectId, string phaseCode)
    {
        using var conn = dbFactory.CreateConnection();
        var phase = await conn.QueryFirstOrDefaultAsync<ProjectPhase>(
            "SELECT * FROM projectphases WHERE ProjectID=@projectId AND PhaseCode=@phaseCode",
            new { projectId, phaseCode });
        if (phase == null) return NotFound(new { Message = "阶段不存在" });

        var tasks = await conn.QueryAsync<WorkAssignment>(
            @"SELECT wa.*, u.DisplayName AS AssignedUserName
              FROM work_assignments wa
              LEFT JOIN users u ON wa.AssignedUserID = u.UserID
              WHERE wa.PhaseID=@phaseId ORDER BY wa.AssignmentID",
            new { phaseId = phase.PhaseID });
        return Ok(tasks);
    }

    /// <summary>添加作业项</summary>
    [HttpPost("assignments")]
    public async Task<IActionResult> CreateAssignment([FromBody] CreateWorkAssignmentRequest req)
    {
        using var conn = dbFactory.CreateConnection();
        await conn.ExecuteAsync(
            @"INSERT INTO work_assignments (PhaseID, TaskCode, TaskName, AssignedUserID, PlannedStart, PlannedEnd, Description)
              VALUES (@PhaseID, @TaskCode, @TaskName, @AssignedUserID, @PlannedStart, @PlannedEnd, @Description)", req);
        return Ok(new { Message = "作业项添加成功" });
    }

    /// <summary>更新作业项状态</summary>
    [HttpPut("assignments/{assignmentId}")]
    public async Task<IActionResult> UpdateAssignment(int assignmentId, [FromBody] WorkAssignment wa)
    {
        using var conn = dbFactory.CreateConnection();
        await conn.ExecuteAsync(
            @"UPDATE work_assignments SET Status=@Status, ActualStart=@ActualStart, ActualEnd=@ActualEnd
              WHERE AssignmentID=@assignmentId",
            new { wa.Status, wa.ActualStart, wa.ActualEnd, assignmentId });
        return Ok(new { Message = "作业项已更新" });
    }

    /// <summary>删除作业项</summary>
    [HttpDelete("assignments/{assignmentId}")]
    public async Task<IActionResult> DeleteAssignment(int assignmentId)
    {
        using var conn = dbFactory.CreateConnection();
        await conn.ExecuteAsync("DELETE FROM work_assignments WHERE AssignmentID=@assignmentId", new { assignmentId });
        return Ok(new { Message = "已删除" });
    }

    // ==================== 用户列表 ====================

    [HttpGet("users")]
    public async Task<IActionResult> GetUsers()
    {
        using var conn = dbFactory.CreateConnection();
        return Ok(await conn.QueryAsync<User>(
            "SELECT UserID, Username, DisplayName, Role, Email FROM users ORDER BY UserID"));
    }

    // ==================== 项目日志 ====================

    [HttpGet("{projectId}/logs")]
    public async Task<IActionResult> GetLogs(string projectId)
    {
        using var conn = dbFactory.CreateConnection();
        return Ok(await conn.QueryAsync<ProjectLog>(
            "SELECT * FROM project_logs WHERE ProjectID=@projectId ORDER BY CreatedAt DESC LIMIT 200",
            new { projectId }));
    }

    // ==================== 统计报告 & 甘特图 ====================

    /// <summary>获取项目统计报告</summary>
    [HttpGet("{projectId}/report")]
    public async Task<IActionResult> GetReport(string projectId)
    {
        var report = await analysisService.GenerateReportAsync(projectId);
        return Ok(report);
    }

    /// <summary>获取项目甘特图数据（计划 vs 实绩）</summary>
    [HttpGet("{projectId}/gantt")]
    public async Task<IActionResult> GetGantt(string projectId)
    {
        var gantt = await analysisService.GetGanttDataAsync(projectId);
        return Ok(gantt);
    }

    // ==================== 辅助方法 ====================

    private static async Task UpdateWarningLevel(System.Data.IDbConnection conn, string projectId)
    {
        var failedCount = await conn.QueryFirstOrDefaultAsync<int>(
            "SELECT COUNT(*) FROM projectphases WHERE ProjectID=@projectId AND ReviewStatus='Failed'",
            new { projectId });
        var overdueCount = await conn.QueryFirstOrDefaultAsync<int>(
            @"SELECT COUNT(*) FROM projectphases WHERE ProjectID=@projectId
              AND ReviewStatus='Pending' AND PlannedEndDate < CURDATE()",
            new { projectId });

        var total = failedCount + overdueCount;
        string level = total switch
        {
            >= 3 => "Warning_Level3",
            >= 2 => "Warning_Level2",
            >= 1 => "Warning_Level1",
            _ => "Active"
        };

        await conn.ExecuteAsync(
            "UPDATE projects SET OverallStatus=@level WHERE ProjectID=@projectId AND OverallStatus != 'Completed'",
            new { level, projectId });
    }

    private static async Task WriteLog(System.Data.IDbConnection conn, string projectId,
        string action, string detail, int operatorId)
    {
        await conn.ExecuteAsync(
            "INSERT INTO project_logs (ProjectID, Action, Detail, OperatorID) VALUES (@pid, @action, @detail, @uid)",
            new { pid = projectId, action, detail, uid = operatorId });
    }
}
