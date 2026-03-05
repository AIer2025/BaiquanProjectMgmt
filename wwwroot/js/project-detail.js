/**
 * =========================================================
 * 百泉聚兴项目管理系统 V2.0 - 项目详情页逻辑 (v2.1 bugfix)
 * =========================================================
 */

let currentProjectId = '';
let currentProjectType = 'DL';
let currentPhases = [];
let currentUsers = [];
let currentActivePhaseCode = '';

// 注意：PHASE_ORDER / PHASE_NAMES / RD_PHASE_ORDER / RD_PHASE_NAMES
// 已在 utils.js 中定义为全局变量，此处直接引用，不重复声明

function getPhaseNames() { return currentProjectType === 'RD' ? RD_PHASE_NAMES : PHASE_NAMES; }
function getPhaseName(code) { return getPhaseNames()[code] || code; }

/* ========== 初始化 ========== */
async function initProjectDetail() {
    currentProjectId = getUrlParam('id');
    if (!currentProjectId) {
        alert('未指定项目ID');
        location.href = 'index.html';
        return;
    }

    // 立即更新面包屑，不等任何异步
    document.getElementById('breadcrumbProjectId').textContent = currentProjectId;
    initTabs('#detailTabs');

    // 加载用户列表（失败不影响主流程）
    try { currentUsers = await ProjectApi.getUsers(); } catch(e) { currentUsers = []; }

    // 获取项目类型（失败默认DL）
    try {
        const proj = await ProjectApi.getProject(currentProjectId);
        currentProjectType = (gf(proj,'ProjectType','projectType') || 'DL').toUpperCase();
    } catch(e) {
        console.warn('获取项目类型失败，使用默认DL:', e.message);
    }

    // 更新stepper标题
    const stepperTitle = document.getElementById('stepperTitle');
    if (stepperTitle) {
        stepperTitle.textContent = currentProjectType === 'RD'
            ? '项目阶段进度 (6阶段门控 - 研发项目)'
            : '项目阶段进度 (8阶段门控 - 交付项目)';
    }

    // 填充Issue阶段选项
    const phaseSelect = document.getElementById('newIssuePhase');
    if (phaseSelect) {
        const phaseList = currentProjectType === 'RD'
            ? RD_PHASE_ORDER.map(c => ({code:c, name:RD_PHASE_NAMES[c]}))
            : PHASE_ORDER.map(c => ({code:c, name:PHASE_NAMES[c]}));
        phaseSelect.innerHTML = phaseList.map(p =>
            `<option value="${p.code}">${p.code} - ${p.name}</option>`
        ).join('');
    }

    // 填充Issue分配人
    const assignSel = document.getElementById('newIssueAssignee');
    if (assignSel && currentUsers.length) {
        currentUsers.forEach(u => {
            const uid = gf(u,'UserID','userID');
            const name = gf(u,'DisplayName','displayName') || gf(u,'Username','username');
            const opt = document.createElement('option');
            opt.value = uid; opt.textContent = name;
            assignSel.appendChild(opt);
        });
    }

    // 并行加载各模块，互不阻塞
    await Promise.allSettled([
        loadProjectReport(),
        loadPhases(),
    ]);

    // 甘特图/Issue/日志 延迟加载（不阻塞主页面）
    loadGantt().catch(e => console.warn('甘特图加载失败:', e));
    loadIssues().catch(e => console.warn('Issue加载失败:', e));
    loadLogs().catch(e => console.warn('日志加载失败:', e));
}

/* ========== 项目报告 ========== */
async function loadProjectReport() {
    const projTitle    = document.getElementById('projTitle');
    const projStatus   = document.getElementById('projStatus');
    const progressRate = document.getElementById('progressRate');
    const progressBar  = document.getElementById('progressBar');
    const teamInfo     = document.getElementById('teamInfo');
    const warnEl       = document.getElementById('warningContainer');

    try {
        const data = await ProjectApi.getReport(currentProjectId);

        const pid    = gf(data,'ProjectID','projectID') || currentProjectId;
        const name   = gf(data,'ProjectName','projectName') || '';
        const rate   = Number(gf(data,'ProgressRate','progressRate') || 0);
        const status = gf(data,'OverallStatus','overallStatus') || '';
        const team   = gf(data,'Team','team');

        if (projTitle)    projTitle.textContent = `${pid} - ${name}`;
        if (projStatus)   projStatus.innerHTML  = statusBadge(status);
        if (progressRate) progressRate.textContent = rate.toFixed(1) + '%';
        if (progressBar) {
            progressBar.style.width = rate + '%';
            progressBar.className   = 'progress-bar-fill ' + progressColor(rate);
        }

        if (team && teamInfo) {
            teamInfo.innerHTML = `
                <div class="text-sm text-muted mb-8">项目团队</div>
                <div class="grid-2 gap-8 text-sm">
                    <div><span class="text-muted">项目经理:</span> ${escHtml(gf(team,'ProjectManager','projectManager')||'未指定')}</div>
                    <div><span class="text-muted">硬件负责人:</span> ${escHtml(gf(team,'HardwareLeader','hardwareLeader')||'—')}</div>
                    <div><span class="text-muted">软件负责人:</span> ${escHtml(gf(team,'SoftwareLeader','softwareLeader')||'—')}</div>
                    <div><span class="text-muted">交付工程师:</span> ${escHtml(gf(team,'DeliveryEngineer','deliveryEngineer')||'—')}</div>
                </div>`;
        }

        // 预警
        const warnings = gf(data,'IssueWarnings','issueWarnings') || [];
        if (warnEl) {
            warnEl.innerHTML = warnings.length
                ? warnings.map(w => {
                    let cls = 'v1';
                    if (w.includes('严重')) cls = 'v3';
                    else if (w.includes('警示')) cls = 'v2';
                    return `<div class="warning-box ${cls}">${escHtml(w)}</div>`;
                  }).join('')
                : '<div class="text-sm text-muted" style="padding:8px 0;">✅ 暂无预警信息</div>';
        }

        // Issue统计
        const istat = gf(data,'IssueStat','issueStat');
        const issueStatEl = document.getElementById('issueStatSummary');
        if (istat && issueStatEl) {
            issueStatEl.innerHTML = `
                <div class="issue-stat-bar">
                    <span>总计: <b>${gf(istat,'TotalIssues','totalIssues')||0}</b></span>
                    <span class="text-danger">已提出: <b>${gf(istat,'OpenCount','openCount')||0}</b></span>
                    <span class="text-warning">研讨中: <b>${gf(istat,'InProgressCount','inProgressCount')||0}</b></span>
                    <span class="text-accent">已解决: <b>${gf(istat,'ResolvedCount','resolvedCount')||0}</b></span>
                    <span class="text-success">已关闭: <b>${gf(istat,'ClosedCount','closedCount')||0}</b></span>
                </div>`;
        }

        // 成果物概览
        const docs   = gf(data,'SubmittedDeliverables','submittedDeliverables') || [];
        const docEl  = document.getElementById('deliverablesList');
        if (docEl) {
            docEl.innerHTML = docs.length
                ? `<div class="deliverables-overview">${docs.map(d=>`<div class="text-sm deliverable-item">${escHtml(d)}</div>`).join('')}</div>`
                : '<div class="text-sm text-muted">暂无提交文件</div>';
        }

    } catch(err) {
        console.error('loadProjectReport 失败:', err);
        // 友好展示错误，不卡死页面
        if (projTitle)  projTitle.textContent  = currentProjectId + ' (报告加载失败)';
        if (projStatus) projStatus.innerHTML   = '<span class="badge badge-danger">加载失败</span>';
        if (warnEl)     warnEl.innerHTML       = `<div class="warning-box v3">⚠ 报告加载失败: ${escHtml(err.message)}。请检查后端服务和数据库连接。</div>`;
    }
}

/* ========== 阶段 Stepper ========== */
async function loadPhases() {
    const stepperEl = document.getElementById('stepper');
    try {
        currentPhases = await ProjectApi.getPhases(currentProjectId);

        if (!currentPhases || !currentPhases.length) {
            if (stepperEl) stepperEl.innerHTML = '<li class="step"><div class="step-circle">0</div><div class="step-label">暂无阶段数据</div></li>';
            return;
        }

        renderStepper();

        // 默认选中第一个 Pending 阶段，没有则选最后一个
        const activePhase = currentPhases.find(p => gf(p,'ReviewStatus','reviewStatus') === 'Pending')
                         || currentPhases[currentPhases.length - 1];
        if (activePhase) {
            currentActivePhaseCode = gf(activePhase,'PhaseCode','phaseCode');
            await loadPhaseDetail(currentActivePhaseCode);
        }
    } catch(err) {
        console.error('loadPhases 失败:', err);
        if (stepperEl) stepperEl.innerHTML = `<li class="step failed"><div class="step-circle">!</div><div class="step-label">阶段加载失败</div><div class="step-date">${escHtml(err.message)}</div></li>`;
        const panel = document.getElementById('phaseDetailPanel');
        if (panel) panel.innerHTML = `<div class="warning-box v3">⚠ 阶段数据加载失败: ${escHtml(err.message)}</div>`;
    }
}

function renderStepper() {
    const el = document.getElementById('stepper');
    if (!el || !currentPhases.length) return;

    const phaseNames = getPhaseNames();
    el.innerHTML = currentPhases.map((p, i) => {
        const code      = gf(p,'PhaseCode','phaseCode');
        const status    = gf(p,'ReviewStatus','reviewStatus') || 'Pending';
        const confirmed = gf(p,'AdminConfirmed','adminConfirmed');
        const planEnd   = fmtDate(gf(p,'PlannedEndDate','plannedEndDate'));
        const actualEnd = fmtDate(gf(p,'ActualEndDate','actualEndDate'));

        let cls = '';
        if (status === 'Passed' && confirmed)       cls = 'passed';
        else if (status === 'Passed' && !confirmed) cls = 'review-passed';
        else if (status === 'Failed')               cls = 'failed';
        else if (i === currentPhases.findIndex(pp => gf(pp,'ReviewStatus','reviewStatus') === 'Pending')) cls = 'active';

        let circleContent = i + 1;
        if (status === 'Passed' && confirmed) circleContent = '✓';
        else if (status === 'Passed')         circleContent = '⏳';
        else if (status === 'Failed')         circleContent = '✗';

        return `
        <li class="step ${cls}" onclick="onStepClick('${code}')" data-code="${code}" title="${escHtml(phaseNames[code]||code)}">
            <div class="step-circle">${circleContent}</div>
            <div class="step-label">${escHtml(phaseNames[code] || code)}</div>
            <div class="step-date">${planEnd}</div>
            ${actualEnd !== '—' ? `<div class="step-actual">${actualEnd}</div>` : ''}
            ${status === 'Passed' && !confirmed ? '<span class="badge badge-warning" style="font-size:9px;margin-top:2px;">待确认</span>' : ''}
        </li>`;
    }).join('');
}

async function onStepClick(code) {
    currentActivePhaseCode = code;
    document.querySelectorAll('#stepper .step').forEach(s => {
        s.style.outline = s.dataset.code === code ? '2px solid var(--accent)' : 'none';
    });
    // 切换到阶段详情tab
    document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
    document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
    document.querySelector('[data-tab="tab-phase"]')?.classList.add('active');
    document.getElementById('tab-phase')?.classList.add('active');
    await loadPhaseDetail(code);
}

/* ========== 阶段详情面板 ========== */
async function loadPhaseDetail(phaseCode) {
    const panel = document.getElementById('phaseDetailPanel');
    if (!panel) return;

    const phase = currentPhases.find(p => gf(p,'PhaseCode','phaseCode') === phaseCode);
    if (!phase) return;

    const status    = gf(phase,'ReviewStatus','reviewStatus') || 'Pending';
    const confirmed = gf(phase,'AdminConfirmed','adminConfirmed');
    const phaseName = getPhaseName(phaseCode);

    panel.innerHTML = `
        <div class="card">
            <div class="card-header">
                <h3>${escHtml(phaseName)} (${phaseCode})</h3>
                <div class="flex gap-8">
                    ${reviewBadge(status)}
                    ${confirmed ? '<span class="badge badge-success">✔ 管理员已确认</span>' : ''}
                </div>
            </div>
            <div class="card-body">
                <div class="grid-4 gap-16 mb-16 text-sm phase-dates">
                    <div><span class="text-muted">计划开始</span><div class="mt-4">${fmtDate(gf(phase,'PlannedStartDate','plannedStartDate'))}</div></div>
                    <div><span class="text-muted">计划结束</span><div class="mt-4">${fmtDate(gf(phase,'PlannedEndDate','plannedEndDate'))}</div></div>
                    <div><span class="text-muted">实际开始</span><div class="mt-4 text-accent">${fmtDate(gf(phase,'ActualStartDate','actualStartDate'))}</div></div>
                    <div><span class="text-muted">实际结束</span><div class="mt-4 text-success">${fmtDate(gf(phase,'ActualEndDate','actualEndDate'))}</div></div>
                </div>
                ${gf(phase,'ReviewComments','reviewComments') ? `<div class="text-sm mb-12" style="padding:8px;background:var(--accent-dim);border-radius:4px;">💬 评审意见: ${escHtml(gf(phase,'ReviewComments','reviewComments'))}</div>` : ''}

                <!-- 操作按钮 -->
                <div class="btn-group mb-20" id="phaseActions">
                    ${status === 'Pending' ? `
                        <button class="btn btn-success btn-sm" onclick="doReview('${phaseCode}', true)">✓ 评审通过</button>
                        <button class="btn btn-danger btn-sm" onclick="doReview('${phaseCode}', false)">✗ 评审不通过</button>
                    ` : ''}
                    ${status === 'Passed' && !confirmed ? `
                        <button class="btn btn-primary btn-sm" onclick="doAdminConfirm('${phaseCode}')">🔒 管理员确认并推进到下一阶段</button>
                    ` : ''}
                </div>

                <!-- 成果物 -->
                <div class="mb-20">
                    <div class="flex-between mb-8">
                        <h4 class="text-sm font-bold">📄 成果物管理</h4>
                    </div>
                    <div id="phaseDeliverables"><div class="loading-center" style="padding:20px;"><div class="spinner"></div></div></div>
                </div>

                <!-- WBS -->
                <div>
                    <h4 class="text-sm font-bold mb-8">📋 作业分解 (WBS)</h4>
                    <div id="phaseAssignments"><div class="loading-center" style="padding:20px;"><div class="spinner"></div></div></div>
                </div>
            </div>
        </div>
    `;

    // 并行加载成果物和WBS，互不干扰
    await Promise.allSettled([
        loadPhaseDeliverables(phaseCode),
        loadPhaseAssignments(phaseCode),
    ]);
}

/* ========== 评审 ========== */
async function doReview(phaseCode, isPassed) {
    const comments = prompt(`请输入${isPassed ? '通过' : '不通过'}评审意见:`, '');
    if (comments === null) return;
    try {
        await ProjectApi.submitReview(currentProjectId, phaseCode, { isPassed, comments });
        showToast(`${phaseCode} 阶段评审: ${isPassed ? '通过 ✓' : '不通过 ✗'}`, isPassed ? 'success' : 'warning');
        await loadPhases();
        await loadProjectReport();
    } catch(err) {
        showToast('评审失败: ' + err.message, 'danger');
    }
}

/* ========== 管理员确认 ========== */
async function doAdminConfirm(phaseCode) {
    if (!confirmAction(`确认将【${getPhaseName(phaseCode)}】阶段标记为"管理员确认通过"并推进到下一阶段？`)) return;
    try {
        await ProjectApi.adminConfirm(currentProjectId, phaseCode, { confirmed: true });
        showToast('管理员确认完成，项目已推进到下一阶段 ✓', 'success');
        await loadPhases();
        await loadProjectReport();
    } catch(err) {
        showToast('确认失败: ' + err.message, 'danger');
    }
}

/* ========== 成果物管理 ========== */
async function loadPhaseDeliverables(phaseCode) {
    const el = document.getElementById('phaseDeliverables');
    if (!el) return;

    try {
        const data     = await ProjectApi.getDeliverables(currentProjectId, phaseCode);
        const defs     = gf(data,'Definitions','definitions') || [];
        const uploaded = gf(data,'Uploaded','uploaded') || [];

        let html = '<table class="data-table"><thead><tr><th>成果物名称</th><th>允许格式</th><th>大小限制</th><th>必需</th><th>上传状态</th><th>审核状态</th></tr></thead><tbody>';

        if (defs.length) {
            defs.forEach(d => {
                const dname   = gf(d,'DocTemplateName','docTemplateName') || '';
                const req     = gf(d,'IsRequired','isRequired');
                const fmts    = gf(d,'AllowedFormats','allowedFormats') || 'PDF,WORD';
                const maxSize = gf(d,'MaxSizeMB','maxSizeMB');
                const maxCnt  = gf(d,'MaxCount','maxCount');

                const matchList = uploaded.filter(u => gf(u,'DocName','docName') === dname);
                const hasFile   = matchList.length > 0;
                const latest    = matchList[0];
                const upStatus  = hasFile ? (gf(latest,'UploadStatus','uploadStatus') || '已上传') : '未上传';
                const rvStatus  = hasFile ? (gf(latest,'ReviewStatus','reviewStatus') || '未审核') : '—';
                const fileSize  = hasFile ? gf(latest,'FileSizeMB','fileSizeMB') : null;
                const fileFmt   = hasFile ? gf(latest,'FileFormat','fileFormat') : null;

                const uploadBadge = hasFile
                    ? `<span class="badge badge-success">${escHtml(upStatus)}</span>${fileFmt?` <span class="text-xs text-muted">${escHtml(fileFmt)}</span>`:''}${fileSize?` <span class="text-xs text-muted">${parseFloat(fileSize).toFixed(1)}MB</span>`:''}`
                    : '<span class="badge badge-muted">未上传</span>';
                const reviewBadge2 = hasFile
                    ? (rvStatus === '已审核' ? '<span class="badge badge-success">已审核</span>' : '<span class="badge badge-warning">未审核</span>')
                    : '<span class="text-muted">—</span>';

                html += `<tr>
                    <td>${escHtml(dname)}</td>
                    <td><span class="fmt-tags">${fmts.split(',').map(f=>`<span class="fmt-tag">${escHtml(f.trim())}</span>`).join('')}</span></td>
                    <td class="text-xs text-muted">${maxSize ? maxSize+'MB' : '不限'}${maxCnt ? ' / 最多'+maxCnt+'份' : ''}</td>
                    <td>${req ? '<span class="badge badge-danger">必需</span>' : '<span class="badge badge-muted">可选</span>'}</td>
                    <td>${uploadBadge}</td>
                    <td>${reviewBadge2}</td>
                </tr>`;
            });
        } else {
            html += '<tr><td colspan="6" class="text-center text-muted" style="padding:20px;">暂无成果物定义</td></tr>';
        }

        html += '</tbody></table>';
        html += `
        <div class="upload-panel mt-12">
            <div class="flex gap-8 flex-wrap" style="align-items:flex-end;">
                <div class="form-group" style="margin:0;flex:1;min-width:180px;">
                    <label class="form-label">成果物名称</label>
                    <select class="form-control" id="uploadDocName">
                        ${defs.map(d=>`<option value="${escHtml(gf(d,'DocTemplateName','docTemplateName')||'')}">${escHtml(gf(d,'DocTemplateName','docTemplateName')||'')}</option>`).join('')}
                        <option value="__custom__">自定义名称...</option>
                    </select>
                </div>
                <div class="form-group" style="margin:0;">
                    <label class="form-label">选择文件</label>
                    <input type="file" id="uploadFile" class="form-control" style="padding:5px;">
                </div>
                <button class="btn btn-primary btn-sm" onclick="doUploadDeliverable('${phaseCode}')">⬆ 上传</button>
            </div>
            <div class="text-xs text-muted mt-4">上传时会自动校验文件格式与大小限制</div>
        </div>`;

        el.innerHTML = html;
    } catch(err) {
        el.innerHTML = `<div class="text-sm text-danger">成果物加载失败: ${escHtml(err.message)}</div>`;
    }
}

async function doUploadDeliverable(phaseCode) {
    const sel  = document.getElementById('uploadDocName');
    const file = document.getElementById('uploadFile')?.files[0];
    if (!file) { showToast('请选择文件', 'warning'); return; }

    let docName = sel.value;
    if (docName === '__custom__') {
        docName = prompt('请输入自定义成果物名称:');
        if (!docName) return;
    }

    const fd = new FormData();
    fd.append('docName', docName);
    fd.append('file', file);

    try {
        const res = await ProjectApi.uploadDeliverable(currentProjectId, phaseCode, fd);
        const sz  = (res.fileSizeMB || res.FileSizeMB || 0);
        showToast(`成果物上传成功 ✓ (${Number(sz).toFixed(1)}MB)`, 'success');
        await loadPhaseDeliverables(phaseCode);
        await loadProjectReport();
    } catch(err) {
        showToast('上传失败: ' + err.message, 'danger');
    }
}

/* ========== 作业分解 (WBS) ========== */
async function loadPhaseAssignments(phaseCode) {
    const el = document.getElementById('phaseAssignments');
    if (!el) return;

    try {
        const tasks = await ProjectApi.getAssignments(currentProjectId, phaseCode);

        if (!tasks || !tasks.length) {
            el.innerHTML = '<div class="text-sm text-muted">暂无作业分解项</div>';
            return;
        }

        let html = '<table class="data-table"><thead><tr><th>任务编号</th><th>任务名称</th><th>负责人</th><th>计划周期</th><th>状态</th><th>操作</th></tr></thead><tbody>';
        tasks.forEach(t => {
            const aId  = gf(t,'AssignmentID','assignmentID');
            const code = gf(t,'TaskCode','taskCode');
            const name = gf(t,'TaskName','taskName');
            const user = gf(t,'AssignedUserName','assignedUserName') || '未分配';
            const ps   = fmtDate(gf(t,'PlannedStart','plannedStart'));
            const pe   = fmtDate(gf(t,'PlannedEnd','plannedEnd'));
            const st   = gf(t,'Status','status') || 'NotStarted';

            html += `<tr>
                <td class="font-mono text-xs">${escHtml(code)}</td>
                <td>${escHtml(name)}</td>
                <td>${escHtml(user)}</td>
                <td class="text-xs text-muted">${ps} ~ ${pe}</td>
                <td>${taskStatusBadge(st)}</td>
                <td>
                    <select class="form-control" style="width:90px;padding:2px 4px;font-size:11px;" onchange="updateTaskStatus(${aId}, this.value)">
                        <option value="NotStarted" ${st==='NotStarted'?'selected':''}>未开始</option>
                        <option value="InProgress" ${st==='InProgress'?'selected':''}>进行中</option>
                        <option value="Completed"  ${st==='Completed'?'selected':''}>已完成</option>
                        <option value="Blocked"    ${st==='Blocked'?'selected':''}>阻塞</option>
                    </select>
                </td>
            </tr>`;
        });
        html += '</tbody></table>';
        el.innerHTML = html;
    } catch(err) {
        el.innerHTML = `<div class="text-sm text-danger">WBS加载失败: ${escHtml(err.message)}</div>`;
    }
}

async function updateTaskStatus(assignmentId, newStatus) {
    try {
        await ProjectApi.updateAssignment(assignmentId, { status: newStatus });
        showToast('任务状态已更新', 'success');
    } catch(err) {
        showToast('更新失败', 'danger');
    }
}

/* ========== 甘特图 ========== */
async function loadGantt() {
    const el = document.getElementById('ganttChart');
    if (!el) return;

    try {
        const data   = await ProjectApi.getGantt(currentProjectId);
        const phases = gf(data,'Phases','phases') || [];

        if (!phases.length) {
            el.innerHTML = '<div class="empty-state text-sm">暂无甘特图数据（请先设置阶段计划时间）</div>';
            return;
        }

        let minDate = new Date('2099-01-01'), maxDate = new Date('2000-01-01');
        phases.forEach(p => {
            [gf(p,'PlannedStart','plannedStart'), gf(p,'PlannedEnd','plannedEnd'),
             gf(p,'ActualStart','actualStart'), gf(p,'ActualEnd','actualEnd')].forEach(d => {
                if (d) { const dt = new Date(d); if (dt < minDate) minDate=dt; if (dt > maxDate) maxDate=dt; }
            });
        });

        // 如果没有有效日期，提示
        if (minDate > maxDate) {
            el.innerHTML = '<div class="empty-state text-sm">暂无阶段时间数据，请先设置各阶段计划日期</div>';
            return;
        }

        minDate = new Date(minDate.getTime() - 5*86400000);
        maxDate = new Date(maxDate.getTime() + 10*86400000);
        const totalDays = Math.max(1, (maxDate - minDate) / 86400000);

        const pct  = d => d ? ((new Date(d)-minDate)/86400000/totalDays*100) : null;
        const wPct = (d1,d2) => (!d1||!d2) ? 0 : Math.max(0.5,(new Date(d2)-new Date(d1))/86400000/totalDays*100);

        // 月份刻度
        let ticksHtml = '';
        const cur = new Date(minDate); cur.setDate(1);
        while (cur <= maxDate) {
            const pos = pct(cur.toISOString());
            if (pos >= 0 && pos <= 100) ticksHtml += `<div class="gantt-tick" style="left:${pos}%;">${cur.getMonth()+1}月</div>`;
            cur.setMonth(cur.getMonth()+1);
        }

        const todayPos = pct(new Date().toISOString());
        let html = `
        <div class="gantt-legend">
            <span class="gantt-legend-item"><span class="gantt-legend-color" style="background:var(--border);"></span>计划</span>
            <span class="gantt-legend-item"><span class="gantt-legend-color" style="background:var(--accent);"></span>进行中</span>
            <span class="gantt-legend-item"><span class="gantt-legend-color" style="background:var(--success);"></span>已完成</span>
            <span class="gantt-legend-item"><span class="gantt-legend-color" style="background:var(--danger);"></span>超期</span>
        </div>
        <div class="gantt-wrapper">
            <div class="gantt-header-row">
                <div class="gantt-label-col"></div>
                <div class="gantt-track-col" style="position:relative;height:24px;">${ticksHtml}</div>
            </div>`;

        phases.forEach(p => {
            const code      = gf(p,'PhaseCode','phaseCode');
            const pname     = gf(p,'PhaseName','phaseName') || getPhaseName(code);
            const ps = gf(p,'PlannedStart','plannedStart'), pe = gf(p,'PlannedEnd','plannedEnd');
            const as = gf(p,'ActualStart','actualStart'),   ae = gf(p,'ActualEnd','actualEnd');
            const rstatus   = gf(p,'ReviewStatus','reviewStatus');
            const confirmed = gf(p,'AdminConfirmed','adminConfirmed');

            const pLeft = pct(ps), pW = wPct(ps,pe);
            const aLeft = pct(as);
            const aEnd  = ae || (rstatus==='Pending' && as ? new Date().toISOString() : null);
            const aW    = aEnd ? wPct(as,aEnd) : 0;
            const isOver = !ae && pe && new Date()>new Date(pe);
            const isDone = rstatus==='Passed' && confirmed;

            html += `
            <div class="gantt-row">
                <div class="gantt-label-col">
                    <span class="gantt-phase-label">${escHtml(pname)}</span>
                    ${isDone ? '<span class="gantt-phase-done">✓</span>' : ''}
                </div>
                <div class="gantt-track-col">
                    ${pLeft!==null ? `<div class="gantt-bar planned" style="left:${pLeft}%;width:${pW}%;" title="计划: ${fmtDate(ps)} ~ ${fmtDate(pe)}"></div>` : ''}
                    ${aLeft!==null && aW>0 ? `<div class="gantt-bar actual${isDone?' completed':''}${isOver?' overdue':''}" style="left:${aLeft}%;width:${aW}%;"></div>` : ''}
                    ${todayPos!==null ? `<div class="gantt-today" style="left:${todayPos}%;"></div>` : ''}
                </div>
            </div>`;

            (gf(p,'Tasks','tasks')||[]).forEach(t => {
                const tps=gf(t,'PlannedStart','plannedStart'), tpe=gf(t,'PlannedEnd','plannedEnd');
                const tas=gf(t,'ActualStart','actualStart'),   tae=gf(t,'ActualEnd','actualEnd');
                const tst=gf(t,'Status','status');
                const tpL=pct(tps), tpW=wPct(tps,tpe), taL=pct(tas);
                const taEnd=tae||(tst==='InProgress'&&tas?new Date().toISOString():null);
                const taW=taEnd?wPct(tas,taEnd):0;

                html += `
                <div class="gantt-row gantt-task-row">
                    <div class="gantt-label-col gantt-task-label">└ ${escHtml(gf(t,'TaskName','taskName'))}</div>
                    <div class="gantt-track-col">
                        ${tpL!==null ? `<div class="gantt-bar planned task-bar" style="left:${tpL}%;width:${tpW}%;height:6px;top:3px;"></div>` : ''}
                        ${taL!==null&&taW>0 ? `<div class="gantt-bar actual task-bar${tst==='Completed'?' completed':''}" style="left:${taL}%;width:${taW}%;height:6px;top:9px;"></div>` : ''}
                    </div>
                </div>`;
            });
        });

        html += '</div>';
        el.innerHTML = html;
    } catch(err) {
        el.innerHTML = `<div class="text-sm text-danger">甘特图加载失败: ${escHtml(err.message)}</div>`;
    }
}

/* ========== Issue管理 ========== */
async function loadIssues() {
    const el = document.getElementById('issueList');
    if (!el) return;

    try {
        const issues = await ProjectApi.getIssues(currentProjectId);

        if (!issues || !issues.length) {
            el.innerHTML = '<div class="empty-state"><div class="empty-state-icon">✅</div><div>暂无Issue</div></div>';
            return;
        }

        el.innerHTML = issues.map(iss => {
            const id         = gf(iss,'IssueID','issueID');
            const title      = gf(iss,'IssueTitle','issueTitle');
            const desc       = gf(iss,'IssueDescription','issueDescription') || '';
            const priority   = gf(iss,'Priority','priority');
            const status     = gf(iss,'Status','status');
            const phase      = gf(iss,'PhaseCode','phaseCode');
            const assignee   = gf(iss,'AssignedToName','assignedToName') || '未分配';
            const created    = fmtDateTime(gf(iss,'CreatedAt','createdAt'));
            const resolution = gf(iss,'Resolution','resolution') || '';

            return `
            <div class="issue-card">
                <div class="issue-card-top">
                    <div>
                        <span class="issue-title">#${id} ${escHtml(title)}</span>
                        <div class="issue-meta">
                            <span>📌 ${phase}</span>
                            <span>👤 ${escHtml(assignee)}</span>
                            <span>🕐 ${created}</span>
                        </div>
                    </div>
                    <div class="flex gap-8 flex-shrink-0">
                        ${issuePriorityBadge(priority)}
                        ${issueStatusBadge(status)}
                    </div>
                </div>
                ${desc ? `<div class="text-sm text-muted mt-8">${escHtml(desc)}</div>` : ''}
                ${resolution ? `<div class="text-sm text-success mt-8">✅ 解决方案: ${escHtml(resolution)}</div>` : ''}
                <div class="flex gap-8 mt-8">
                    ${status==='Open'       ? `<button class="btn btn-sm btn-warning" onclick="updateIssueStatus(${id},'InProgress')">开始研讨</button>` : ''}
                    ${status==='InProgress' ? `<button class="btn btn-sm btn-success" onclick="resolveIssue(${id})">标记已解决</button>` : ''}
                    ${status==='Resolved'   ? `<button class="btn btn-sm btn-primary" onclick="updateIssueStatus(${id},'Closed')">关闭Issue</button>` : ''}
                    <button class="btn btn-sm" style="opacity:0.5;" onclick="deleteIssueConfirm(${id})">删除</button>
                </div>
            </div>`;
        }).join('');
    } catch(err) {
        el.innerHTML = `<div class="text-sm text-danger">Issue加载失败: ${escHtml(err.message)}</div>`;
    }
}

async function updateIssueStatus(issueId, newStatus) {
    try {
        await ProjectApi.updateIssue(issueId, { status: newStatus });
        showToast('Issue状态已更新', 'success');
        await loadIssues();
        await loadProjectReport();
    } catch(err) { showToast('更新失败: ' + err.message, 'danger'); }
}

async function resolveIssue(issueId) {
    const resolution = prompt('请输入解决方案:');
    if (resolution === null) return;
    try {
        await ProjectApi.updateIssue(issueId, { status: 'Resolved', resolution });
        showToast('Issue已标记为解决 ✓', 'success');
        await loadIssues();
        await loadProjectReport();
    } catch(err) { showToast('操作失败: ' + err.message, 'danger'); }
}

async function deleteIssueConfirm(issueId) {
    if (!confirmAction(`确认删除 Issue #${issueId}？此操作不可恢复。`)) return;
    try {
        await ProjectApi.deleteIssue(issueId);
        showToast('Issue已删除', 'info');
        await loadIssues();
        await loadProjectReport();
    } catch(err) { showToast('删除失败: ' + err.message, 'danger'); }
}

function showCreateIssueModal() { openModal('createIssueModal'); }

async function doCreateIssue() {
    const title      = document.getElementById('newIssueTitle').value.trim();
    const desc       = document.getElementById('newIssueDesc').value.trim();
    const phase      = document.getElementById('newIssuePhase').value;
    const priority   = document.getElementById('newIssuePriority').value;
    const assignedTo = document.getElementById('newIssueAssignee').value;

    if (!title) { showToast('请输入Issue标题', 'warning'); return; }

    try {
        await ProjectApi.createIssue({
            projectID: currentProjectId, phaseCode: phase,
            issueTitle: title, issueDescription: desc,
            priority, assignedTo: assignedTo ? parseInt(assignedTo) : null, createdBy: 1
        });
        showToast('Issue创建成功 ✓', 'success');
        closeModal('createIssueModal');
        document.getElementById('newIssueTitle').value = '';
        document.getElementById('newIssueDesc').value  = '';
        await loadIssues();
        await loadProjectReport();
    } catch(err) { showToast('创建失败: ' + err.message, 'danger'); }
}

/* ========== 日志 ========== */
async function loadLogs() {
    const el = document.getElementById('logList');
    if (!el) return;
    try {
        const logs = await ProjectApi.getLogs(currentProjectId);
        if (!logs || !logs.length) {
            el.innerHTML = '<div class="text-sm text-muted">暂无日志</div>';
            return;
        }
        el.innerHTML = logs.map(l => {
            const action = gf(l,'Action','action');
            const detail = gf(l,'Detail','detail');
            const time   = fmtDateTime(gf(l,'CreatedAt','createdAt'));
            return `<div class="log-row flex-between text-sm">
                <div><span class="badge badge-primary">${escHtml(action)}</span> ${escHtml(detail)}</div>
                <span class="text-muted text-xs flex-shrink-0">${time}</span>
            </div>`;
        }).join('');
    } catch(err) {
        el.innerHTML = `<div class="text-sm text-danger">日志加载失败: ${escHtml(err.message)}</div>`;
    }
}
