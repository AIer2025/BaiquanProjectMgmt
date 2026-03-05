/**
 * =========================================================
 * 百泉聚兴项目管理系统 V2.0 - 主应用逻辑 (app.js)
 * 负责: 仪表盘渲染 / 动态侧边栏 / 项目看板
 * =========================================================
 */

/* ========== 动态侧边栏 ========== */
async function buildSidebar(containerId, currentId) {
    const nav = document.getElementById(containerId);
    if (!nav) return;

    try {
        const dash = await ProjectApi.getDashboard();
        const notStarted = (dash.dlNotStarted || dash.DlNotStarted) || [];
        const inProgress  = (dash.dlInProgress || dash.DlInProgress) || [];
        const completed   = (dash.dlCompleted  || dash.DlCompleted)  || [];
        const rdList      = (dash.rdProjects_List || dash.RdProjects_List) || [];

        // 研发项目阶段名称映射
        const RD_PHASE_NAMES = {
            AIP:'项目立项', PCP:'项目编码', UTP:'单体测试',
            ITP:'集成测试', SHP:'软硬件测试', PDP:'项目交付'
        };

        function makeProjectLink(p, icon) {
            const pid  = gf(p,'ProjectID','projectID');
            const name = gf(p,'ProjectName','projectName');
            const phase = gf(p,'CurrentPhaseCode','currentPhaseCode');
            const status = gf(p,'OverallStatus','overallStatus') || '';
            const active = pid === currentId ? 'active' : '';
            let dot = '';
            if (status === 'Completed') dot = '<span class="nav-dot completed"></span>';
            else if (status.includes('Warning')) dot = '<span class="nav-dot warning"></span>';
            return `<a class="nav-item nav-sub-item ${active}" href="project-detail.html?id=${pid}">
                <span class="nav-icon">${icon}</span>
                <span class="nav-item-text">${escHtml(name)}</span>
                ${dot}
            </a>`;
        }

        function makeGroup(title, icon, items, projIcon, groupId, defaultOpen) {
            if (!items.length) return '';
            const openClass = defaultOpen ? 'open' : '';
            const links = items.map(p => makeProjectLink(p, projIcon)).join('');
            return `
            <div class="nav-group-collapsible ${openClass}" id="navGroup_${groupId}">
                <div class="nav-group-header" onclick="toggleNavGroup('navGroup_${groupId}')">
                    <span class="nav-group-title-text">${title}</span>
                    <span class="nav-group-count">${items.length}</span>
                    <span class="nav-group-arrow">▾</span>
                </div>
                <div class="nav-group-children">
                    ${links}
                </div>
            </div>`;
        }

        // 判断哪个分组默认展开（当前项目所在的分组）
        const inNotStarted = notStarted.some(p => gf(p,'ProjectID','projectID') === currentId);
        const inInProgress  = inProgress.some(p => gf(p,'ProjectID','projectID') === currentId);
        const inCompleted   = completed.some(p => gf(p,'ProjectID','projectID') === currentId);
        const inRd          = rdList.some(p => gf(p,'ProjectID','projectID') === currentId);

        nav.innerHTML = `
            <div class="nav-group-title">概览</div>
            <a class="nav-item ${!currentId ? 'active' : ''}" href="index.html">
                <span class="nav-icon">📊</span> 项目看板
            </a>

            <div class="nav-group-title">交付项目</div>
            ${makeGroup('🚀 进行中交付项目', '', inProgress, '📁', 'dl_inprogress', inInProgress || (!inNotStarted && !inCompleted && !inRd && inProgress.length > 0))}
            ${makeGroup('⏳ 未开始交付项目', '', notStarted, '📋', 'dl_notstarted', inNotStarted)}
            ${makeGroup('✅ 已完成交付项目', '', completed,  '🏆', 'dl_completed', inCompleted)}

            <div class="nav-group-title">研发项目</div>
            ${rdList.map(p => makeProjectLink(p, '🔬')).join('')}

            <div class="nav-group-title">系统</div>
            <a class="nav-item" href="#" onclick="showToast('用户管理功能开发中','info');return false;">
                <span class="nav-icon">👥</span> 用户管理
            </a>
            <a class="nav-item" href="#" onclick="showToast('系统设置功能开发中','info');return false;">
                <span class="nav-icon">⚙️</span> 系统设置
            </a>
        `;
    } catch(e) {
        console.error('侧边栏加载失败:', e);
        // 降级显示静态链接
        nav.innerHTML = `
            <div class="nav-group-title">概览</div>
            <a class="nav-item" href="index.html"><span class="nav-icon">📊</span> 项目看板</a>
            <div class="nav-group-title text-danger">⚠ 导航加载失败</div>
        `;
    }
}

function toggleNavGroup(groupId) {
    const el = document.getElementById(groupId);
    if (el) el.classList.toggle('open');
}

/* ========== 全局仪表盘 ========== */
async function renderDashboard() {
    const grid = document.getElementById('projectGrid');
    const statsEl = document.getElementById('dashboardStats');
    if (!grid) return;

    grid.innerHTML = '<div class="loading-center"><div class="spinner"></div><span>加载中...</span></div>';

    try {
        const dash = await ProjectApi.getDashboard();

        // 统计卡片
        if (statsEl) {
            const total    = gf(dash,'TotalProjects','totalProjects') || 0;
            const active   = gf(dash,'ActiveProjects','activeProjects') || 0;
            const warn     = gf(dash,'WarningProjects','warningProjects') || 0;
            const done     = gf(dash,'CompletedProjects','completedProjects') || 0;
            const issues   = gf(dash,'TotalOpenIssues','totalOpenIssues') || 0;
            const critical = gf(dash,'CriticalIssues','criticalIssues') || 0;
            const dlIng    = gf(dash,'DlInProgressCount','dlInProgressCount') || 0;
            const dlNot    = gf(dash,'DlNotStartedCount','dlNotStartedCount') || 0;
            const dlDone   = gf(dash,'DlCompletedCount','dlCompletedCount') || 0;

            statsEl.innerHTML = `
                <div class="stat-card"><div class="stat-number">${total}</div><div class="stat-label">项目总数</div></div>
                <div class="stat-card info"><div class="stat-number">${active}</div><div class="stat-label">进行中</div></div>
                <div class="stat-card warning"><div class="stat-number">${warn}</div><div class="stat-label">预警项目</div></div>
                <div class="stat-card success"><div class="stat-number">${done}</div><div class="stat-label">已完成</div></div>
                <div class="stat-card"><div class="stat-number">${dlIng}</div><div class="stat-label">交付进行中</div></div>
                <div class="stat-card"><div class="stat-number">${dlNot}</div><div class="stat-label">交付未开始</div></div>
                <div class="stat-card success"><div class="stat-number">${dlDone}</div><div class="stat-label">交付已完成</div></div>
                <div class="stat-card danger"><div class="stat-number">${issues}</div><div class="stat-label">待处理Issue</div></div>
                <div class="stat-card danger"><div class="stat-number">${critical}</div><div class="stat-label">紧急Issue</div></div>
            `;
        }

        // 获取所有项目列表用于看板渲染
        const projects = gf(dash,'Projects','projects') || [];
        if (!projects.length) {
            grid.innerHTML = '<div class="empty-state"><div class="empty-state-icon">📋</div><div>暂无项目数据</div></div>';
            return;
        }

        // 按分类渲染项目卡片
        const notStarted = (gf(dash,'DlNotStarted','dlNotStarted') || []);
        const inProgress  = (gf(dash,'DlInProgress','dlInProgress') || []);
        const completed   = (gf(dash,'DlCompleted','dlCompleted') || []);
        const rdProjects  = (gf(dash,'RdProjects_List','rdProjects_List') || []);

        function renderCards(list) {
            return list.map(p => {
                const pid    = gf(p,'ProjectID','projectID') || '';
                const name   = gf(p,'ProjectName','projectName') || '';
                const type   = gf(p,'ProjectType','projectType') || '';
                const phase  = gf(p,'CurrentPhaseCode','currentPhaseCode') || 'PRP';
                const status = gf(p,'OverallStatus','overallStatus') || 'Active';
                const rate   = gf(p,'ProgressRate','progressRate') || 0;
                const issues = gf(p,'OpenIssueCount','openIssueCount') || 0;
                const pm     = gf(p,'ProjectManagerName','projectManagerName') || '';
                const pstart = gf(p,'PlannedStartDate','plannedStartDate');
                const allPhases = type === 'RD'
                    ? ['AIP','PCP','UTP','ITP','SHP','PDP']
                    : PHASE_ORDER;
                const phaseLabel = PHASE_NAMES[phase] || phase;
                const phaseIdx = allPhases.indexOf(phase);
                const totalPhases = allPhases.length;

                return `
                <div class="project-card ${warningClass(status)} animate-in" onclick="location.href='project-detail.html?id=${pid}'">
                    <div class="project-card-top">
                        <span class="project-id">${escHtml(pid)}</span>
                        ${statusBadge(status)}
                    </div>
                    <h4>${escHtml(name)}</h4>
                    <div class="project-card-meta">
                        <span>📌 ${type === 'RD' ? '研发' : '交付'}项目</span>
                        <span>👤 ${escHtml(pm)}</span>
                        ${issues > 0 ? `<span class="text-danger">⚠ ${issues}个Issue</span>` : ''}
                        ${pstart ? `<span class="text-muted">📅 ${fmtDate(pstart)}</span>` : ''}
                    </div>
                    <div style="margin-bottom:8px;">
                        <div class="flex-between text-xs text-muted mb-8">
                            <span>当前: ${phaseLabel}</span>
                            <span>${rate.toFixed(0)}%</span>
                        </div>
                        <div class="progress-bar">
                            <div class="progress-bar-fill ${progressColor(rate)}" style="width:${rate}%"></div>
                        </div>
                    </div>
                    <div class="project-card-footer">
                        <span class="text-xs text-muted">阶段 ${phaseIdx + 1}/${totalPhases}</span>
                        <span class="btn btn-sm btn-primary">查看详情 →</span>
                    </div>
                </div>`;
            }).join('');
        }

        let html = '';

        if (inProgress.length) {
            html += `<div class="dashboard-section-title">
                <span class="section-dot inprogress"></span>🚀 进行中交付项目
                <span class="section-count">${inProgress.length}</span>
            </div>
            <div class="project-grid">${renderCards(inProgress)}</div>`;
        }

        if (notStarted.length) {
            html += `<div class="dashboard-section-title">
                <span class="section-dot notstarted"></span>⏳ 未开始交付项目
                <span class="section-count">${notStarted.length}</span>
            </div>
            <div class="project-grid">${renderCards(notStarted)}</div>`;
        }

        if (rdProjects.length) {
            html += `<div class="dashboard-section-title">
                <span class="section-dot rd"></span>🔬 研发项目
                <span class="section-count">${rdProjects.length}</span>
            </div>
            <div class="project-grid">${renderCards(rdProjects)}</div>`;
        }

        if (completed.length) {
            html += `<div class="dashboard-section-title collapsible-section" onclick="toggleSection('completed-section')">
                <span class="section-dot completed"></span>✅ 已完成交付项目
                <span class="section-count">${completed.length}</span>
                <span class="section-toggle-icon">▾</span>
            </div>
            <div class="project-grid collapsed" id="completed-section">${renderCards(completed)}</div>`;
        }

        grid.innerHTML = html || '<div class="empty-state"><div class="empty-state-icon">📋</div><div>暂无项目数据</div></div>';

    } catch (err) {
        console.error('仪表盘加载失败:', err);
        grid.innerHTML = `<div class="warning-box v3"><strong>⚠ 加载失败</strong> ${escHtml(err.message)}<br><small>请检查后端服务是否启动，以及数据库连接。</small></div>`;
    }
}

function toggleSection(id) {
    const el = document.getElementById(id);
    if (el) el.classList.toggle('collapsed');
}
