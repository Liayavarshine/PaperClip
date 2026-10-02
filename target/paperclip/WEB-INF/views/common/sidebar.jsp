<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<aside class="app-sidebar">
    <div class="sidebar-brand">
        <div class="brand-icon-box">
            <i class="bi bi-cpu-fill"></i>
        </div>
        <div class="ms-2">
            <div class="brand-title">PaperClip</div>
            <div class="brand-subtitle">AI Agent Orchestrator</div>
        </div>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-section-title">Core Management</div>
        <a href="${pageContext.request.contextPath}/dashboard" class="sidebar-link ${activePage == 'dashboard' ? 'active' : ''}">
            <i class="bi bi-grid-1x2-fill"></i>
            <span>Dashboard</span>
        </a>
        <a href="${pageContext.request.contextPath}/agents" class="sidebar-link ${activePage == 'agents' ? 'active' : ''}">
            <i class="bi bi-robot"></i>
            <span>AI Agents &amp; Org</span>
        </a>
        <a href="${pageContext.request.contextPath}/projects" class="sidebar-link ${activePage == 'projects' ? 'active' : ''}">
            <i class="bi bi-briefcase-fill"></i>
            <span>Projects &amp; Goals</span>
        </a>
        <a href="${pageContext.request.contextPath}/tasks" class="sidebar-link ${activePage == 'tasks' ? 'active' : ''}">
            <i class="bi bi-kanban-fill"></i>
            <span>Task Board</span>
        </a>

        <div class="nav-section-title mt-3">Governance &amp; Review</div>
        <a href="${pageContext.request.contextPath}/approvals" class="sidebar-link ${activePage == 'approvals' ? 'active' : ''}">
            <i class="bi bi-check2-circle"></i>
            <span>Human Approvals</span>
            <c:if test="${not empty stats and stats.awaitingApprovalTasks > 0}">
                <span class="badge bg-warning text-dark rounded-pill ms-auto px-2">${stats.awaitingApprovalTasks}</span>
            </c:if>
        </a>
        <a href="${pageContext.request.contextPath}/activity-logs" class="sidebar-link ${activePage == 'activities' ? 'active' : ''}">
            <i class="bi bi-activity"></i>
            <span>Activity Logs</span>
        </a>
        <a href="${pageContext.request.contextPath}/xml-center" class="sidebar-link ${activePage == 'xml-center' ? 'active' : ''}">
            <i class="bi bi-filetype-xml text-warning"></i>
            <span>AJAX &amp; XML Hub</span>
            <span class="badge bg-primary-subtle text-primary rounded-pill ms-auto px-2" style="font-size: 0.65rem;">API</span>
        </a>
        <a href="${pageContext.request.contextPath}/settings" class="sidebar-link ${activePage == 'settings' ? 'active' : ''}">
            <i class="bi bi-gear-fill"></i>
            <span>Settings &amp; AI Key</span>
        </a>
    </nav>

    <div class="sidebar-footer">
        <div class="sidebar-user-card justify-content-between">
            <div class="d-flex align-items-center">
                <div class="rounded-circle bg-primary text-white d-flex align-items-center justify-content-center fw-bold me-2" style="width: 32px; height: 32px; font-size: 0.8rem;">
                    ${not empty sessionScope.user ? sessionScope.user.fullName.substring(0,1) : 'A'}
                </div>
                <div class="overflow-hidden" style="max-width: 120px;">
                    <div class="small fw-semibold text-truncate text-white">${not empty sessionScope.user ? sessionScope.user.fullName : 'Admin'}</div>
                    <div class="text-muted" style="font-size: 0.7rem;">${not empty sessionScope.user ? sessionScope.user.role : 'ADMIN'}</div>
                </div>
            </div>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-sm btn-outline-danger p-1 px-2" title="Log Out">
                <i class="bi bi-box-arrow-right"></i>
            </a>
        </div>
    </div>
</aside>
