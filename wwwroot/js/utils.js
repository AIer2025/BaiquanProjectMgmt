/**
 * =========================================================
 * 百泉聚兴项目管理系统 V2.0 - 公共工具函数
 * =========================================================
 */

/* ---------- 日期格式化 ---------- */
function fmtDate(d) {
    if (!d) return '—';
    const dt = new Date(d);
    if (isNaN(dt.getTime())) return '—';
    return `${dt.getFullYear()}-${String(dt.getMonth()+1).padStart(2,'0')}-${String(dt.getDate()).padStart(2,'0')}`;
}
function fmtDateTime(d) {
    if (!d) return '—';
    const dt = new Date(d);
    if (isNaN(dt.getTime())) return '—';
    return `${fmtDate(d)} ${String(dt.getHours()).padStart(2,'0')}:${String(dt.getMinutes()).padStart(2,'0')}`;
}

/* ---------- 字段兼容(camelCase / PascalCase) ---------- */
function gf(obj, ...keys) {
    if (!obj) return null;
    for (const k of keys) {
        if (obj[k] !== undefined && obj[k] !== null) return obj[k];
        const lk = k.charAt(0).toLowerCase() + k.slice(1);
        if (obj[lk] !== undefined && obj[lk] !== null) return obj[lk];
    }
    return null;
}

/* ---------- 阶段常量 ---------- */
// 交付项目 8 阶段
const PHASE_ORDER = ['PRP','HIP','ICP','SDP','ODP','MVP','FVP','CDP'];
const PHASE_NAMES = {
    PRP:'方案设计', HIP:'硬件集成', ICP:'工控封装', SDP:'单平台调试',
    ODP:'联机调试', MVP:'带料验证', FVP:'出厂验证', CDP:'现场交付'
};
// 研发项目 6 阶段
const RD_PHASE_ORDER = ['AIP','PCP','UTP','ITP','SHP','PDP'];
const RD_PHASE_NAMES = {
    AIP:'项目立项', PCP:'项目编码', UTP:'单体测试',
    ITP:'集成测试', SHP:'软硬件测试', PDP:'项目交付'
};
// 合并查询用（详情页使用各自的，这里供通用场合兜底）
const ALL_PHASE_NAMES = Object.assign({}, PHASE_NAMES, RD_PHASE_NAMES);

/* ---------- 状态徽标 ---------- */
function statusBadge(status) {
    const s = status || '';
    if (s === 'Completed')       return '<span class="badge badge-success">已完成</span>';
    if (s === 'Warning_Level3')  return '<span class="badge badge-danger">严重预警</span>';
    if (s === 'Warning_Level2')  return '<span class="badge badge-warning">警示预警</span>';
    if (s === 'Warning_Level1')  return '<span class="badge badge-info">初步预警</span>';
    return '<span class="badge badge-primary">进行中</span>';
}
function reviewBadge(status) {
    if (status === 'Passed') return '<span class="badge badge-success">已通过</span>';
    if (status === 'Failed') return '<span class="badge badge-danger">未通过</span>';
    return '<span class="badge badge-muted">待评审</span>';
}
function issuePriorityBadge(p) {
    if (p === 'Critical') return '<span class="badge badge-danger">紧急</span>';
    if (p === 'High')     return '<span class="badge badge-warning">高</span>';
    if (p === 'Medium')   return '<span class="badge badge-info">中</span>';
    return '<span class="badge badge-muted">低</span>';
}
function issueStatusBadge(s) {
    if (s === 'Open')       return '<span class="badge badge-danger">已提出</span>';
    if (s === 'InProgress') return '<span class="badge badge-warning">研讨中</span>';
    if (s === 'Resolved')   return '<span class="badge badge-info">已解决</span>';
    if (s === 'Closed')     return '<span class="badge badge-success">已关闭</span>';
    return '<span class="badge badge-muted">—</span>';
}
function taskStatusBadge(s) {
    if (s === 'Completed')  return '<span class="badge badge-success">已完成</span>';
    if (s === 'InProgress') return '<span class="badge badge-info">进行中</span>';
    if (s === 'Blocked')    return '<span class="badge badge-danger">阻塞</span>';
    return '<span class="badge badge-muted">未开始</span>';
}

/* ---------- 项目卡片 CSS 类 ---------- */
function warningClass(status) {
    const s = status || '';
    if (s === 'Warning_Level3') return 'warning-3';
    if (s === 'Warning_Level2') return 'warning-2';
    if (s === 'Warning_Level1') return 'warning-1';
    if (s === 'Completed')      return 'completed';
    return '';
}

/* ---------- 进度条颜色 ---------- */
function progressColor(rate) {
    if (rate >= 80) return 'success';
    if (rate >= 40) return '';
    if (rate > 0)   return 'warning';
    return '';
}

/* ---------- 简易 Toast 提示 ---------- */
function showToast(msg, type = 'info') {
    let box = document.getElementById('toast-container');
    if (!box) {
        box = document.createElement('div');
        box.id = 'toast-container';
        box.style.cssText = 'position:fixed;top:70px;right:24px;z-index:9999;display:flex;flex-direction:column;gap:8px;pointer-events:none;';
        document.body.appendChild(box);
    }
    const colors = { success:'var(--success)', danger:'var(--danger)', warning:'var(--warning)', info:'var(--accent)' };
    const el = document.createElement('div');
    el.style.cssText = `padding:10px 20px;border-radius:6px;background:var(--bg-card);border-left:4px solid ${colors[type]||colors.info};color:var(--text-primary);font-size:13px;box-shadow:var(--shadow);animation:fadeIn 0.3s ease;max-width:360px;pointer-events:auto;`;
    el.textContent = msg;
    box.appendChild(el);
    setTimeout(() => { el.style.transition='opacity 0.3s'; el.style.opacity='0'; setTimeout(() => el.remove(), 300); }, 3000);
}

/* ---------- 简易确认对话框 ---------- */
function confirmAction(msg) { return confirm(msg); }

/* ---------- Modal 工具 ---------- */
function openModal(id)  { const m = document.getElementById(id); if (m) m.classList.add('show'); }
function closeModal(id) { const m = document.getElementById(id); if (m) m.classList.remove('show'); }

/* ---------- Tab 切换 ---------- */
function initTabs(container) {
    const el = document.querySelector(container);
    if (!el) return;
    el.querySelectorAll('.tab').forEach(tab => {
        tab.addEventListener('click', () => {
            el.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
            el.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
            tab.classList.add('active');
            const target = document.getElementById(tab.dataset.tab);
            if (target) target.classList.add('active');
        });
    });
}

/* ---------- URL 参数 ---------- */
function getUrlParam(key) {
    return new URLSearchParams(window.location.search).get(key);
}

/* ---------- HTML 转义 ---------- */
function escHtml(s) {
    if (s === null || s === undefined) return '';
    return String(s)
        .replace(/&/g,'&amp;')
        .replace(/</g,'&lt;')
        .replace(/>/g,'&gt;')
        .replace(/"/g,'&quot;');
}
