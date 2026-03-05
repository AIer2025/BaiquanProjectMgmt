/**
 * =========================================================
 * 百泉聚兴项目管理系统 V2.0 - API 请求封装
 * =========================================================
 */

const API_BASE = window.location.origin + '/api';

/* ---------- 通用请求工具 ---------- */
async function apiGet(path) {
    const r = await fetch(`${API_BASE}${path}`);
    if (!r.ok) {
        let msg = `请求失败: ${r.status}`;
        try { const j = await r.json(); msg = j.message || j.Message || msg; } catch {}
        throw new Error(msg);
    }
    return r.json();
}
async function apiPost(path, body) {
    const r = await fetch(`${API_BASE}${path}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body)
    });
    if (!r.ok) {
        let msg = `请求失败: ${r.status}`;
        try { const j = await r.json(); msg = j.message || j.Message || msg; } catch {}
        throw new Error(msg);
    }
    return r.json();
}
async function apiPut(path, body) {
    const r = await fetch(`${API_BASE}${path}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body)
    });
    if (!r.ok) {
        let msg = `请求失败: ${r.status}`;
        try { const j = await r.json(); msg = j.message || j.Message || msg; } catch {}
        throw new Error(msg);
    }
    return r.json();
}
async function apiDelete(path) {
    const r = await fetch(`${API_BASE}${path}`, { method: 'DELETE' });
    if (!r.ok) throw new Error(`删除失败: ${r.status}`);
    return r.json();
}
async function apiUpload(path, formData) {
    const r = await fetch(`${API_BASE}${path}`, { method: 'POST', body: formData });
    if (!r.ok) {
        let msg = `上传失败: ${r.status}`;
        try { const j = await r.json(); msg = j.message || j.Message || msg; } catch {}
        throw new Error(msg);
    }
    return r.json();
}

/* ========== Project API ========== */
const ProjectApi = {
    // 仪表盘（含交付三类分组）
    getDashboard:          ()    => apiGet('/Project/dashboard'),
    // 项目列表
    fetchAll:              ()    => apiGet('/Project/delivery-projects'),
    fetchDeliveryGrouped:  ()    => apiGet('/Project/delivery-projects'),
    fetchDeliveryByStatus: (sub) => apiGet(`/Project/delivery-projects?subStatus=${sub}`),
    fetchRd:               ()    => apiGet('/Project/rd-projects'),
    fetchList:             (type)=> apiGet(`/Project/list${type ? '?type='+type : ''}`),
    // 项目详情
    getProject:            (id)  => apiGet(`/Project/${id}`),
    // 创建项目
    createProject:         (data)=> apiPost('/Project/create', data),
    // 阶段
    getPhases:             (id)  => apiGet(`/Project/${id}/phases`),
    setPhaseSchedule:      (id, d) => apiPost(`/Project/${id}/phases/schedule`, d),
    // 评审
    submitReview:          (id, code, data) => apiPost(`/Project/${id}/review/${code}`, data),
    // 管理员确认
    adminConfirm:          (id, code, data) => apiPost(`/Project/${id}/admin-confirm/${code}`, data),
    // 统计报告
    getReport:             (id)  => apiGet(`/Project/${id}/report`),
    // 甘特图
    getGantt:              (id)  => apiGet(`/Project/${id}/gantt`),
    // 成果物
    getDeliverables:       (id, code) => apiGet(`/Project/${id}/deliverables/${code}`),
    uploadDeliverable:     (id, code, formData) => apiUpload(`/Project/${id}/deliverables/${code}/upload`, formData),
    reviewDeliverable:     (docId, data) => apiPost(`/Project/deliverables/${docId}/review`, data),
    // 成果物定义
    getDeliverableDefs:    (id)  => apiGet(`/Project/${id}/deliverable-defs`),
    addDeliverableDef:     (data)=> apiPost('/Project/deliverable-defs', data),
    updateDeliverableDef:  (defId, data) => apiPut(`/Project/deliverable-defs/${defId}`, data),
    deleteDeliverableDef:  (defId)=> apiDelete(`/Project/deliverable-defs/${defId}`),
    initDeliverableDefs:   (id)  => apiPost(`/Project/${id}/init-deliverable-defs`, {}),
    initRdDeliverableDefs: (id)  => apiPost(`/Project/${id}/init-rd-deliverable-defs`, {}),
    // 作业分解
    getAssignments:        (id, code) => apiGet(`/Project/${id}/assignments/${code}`),
    createAssignment:      (data)=> apiPost('/Project/assignments', data),
    updateAssignment:      (aId, data) => apiPut(`/Project/assignments/${aId}`, data),
    deleteAssignment:      (aId) => apiDelete(`/Project/assignments/${aId}`),
    // Issue
    getIssues:             (id, phaseCode, status) => {
        let q = `/Issue/project/${id}`;
        const params = [];
        if (phaseCode) params.push(`phaseCode=${phaseCode}`);
        if (status)    params.push(`status=${status}`);
        if (params.length) q += '?' + params.join('&');
        return apiGet(q);
    },
    getIssueStats:         (id)  => apiGet(`/Issue/project/${id}/stats`),
    createIssue:           (data)=> apiPost('/Issue', data),
    updateIssue:           (iId, data) => apiPut(`/Issue/${iId}`, data),
    deleteIssue:           (iId) => apiDelete(`/Issue/${iId}`),
    // 日志
    getLogs:               (id)  => apiGet(`/Project/${id}/logs`),
    // 用户
    getUsers:              ()    => apiGet('/Project/users'),
};
