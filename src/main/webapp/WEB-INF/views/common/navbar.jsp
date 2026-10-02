<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<header class="app-topbar">
    <div class="d-flex align-items-center">
        <button class="btn btn-sm btn-outline-secondary d-lg-none me-3" id="sidebarToggleBtn" type="button">
            <i class="bi bi-list fs-5"></i>
        </button>
        <div>
            <h5 class="m-0 fw-bold">${not empty pageHeading ? pageHeading : 'AI Agent Orchestration'}</h5>
            <small class="text-muted d-none d-sm-inline">CampusHub Innovations &bull; Virtual AI Workspace</small>
        </div>
    </div>

    <div class="d-flex align-items-center gap-2">
        <!-- Theme Toggle Button (Cookie Sync) -->
        <button class="btn btn-sm btn-outline-secondary rounded-pill px-3 py-1" id="themeToggleBtn" type="button" title="Toggle Light/Dark Theme">
            <i id="themeIcon" class="bi bi-sun-fill text-warning"></i>
            <span class="ms-1 d-none d-md-inline small">Theme</span>
        </button>

        <!-- Quick Create Dropdown -->
        <div class="dropdown">
            <button class="btn btn-sm btn-primary rounded-pill px-3 py-1 dropdown-toggle" type="button" data-bs-toggle="dropdown">
                <i class="bi bi-plus-lg me-1"></i> Quick Action
            </button>
            <ul class="dropdown-menu dropdown-menu-end shadow">
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/tasks?action=new"><i class="bi bi-plus-circle text-primary me-2"></i>Create New Task</a></li>
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/agents?action=new"><i class="bi bi-robot text-success me-2"></i>Add AI Agent</a></li>
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/projects?action=new"><i class="bi bi-folder-plus text-info me-2"></i>New Project / Goal</a></li>
                <li><hr class="dropdown-divider"></li>
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/approvals"><i class="bi bi-check2-circle text-warning me-2"></i>Review Approvals</a></li>
            </ul>
        </div>

        <!-- User Dropdown -->
        <div class="dropdown ms-1">
            <button class="btn btn-sm btn-outline-secondary rounded-circle p-0" type="button" data-bs-toggle="dropdown" style="width: 36px; height: 36px;">
                <span class="fw-bold">${not empty sessionScope.user ? sessionScope.user.fullName.substring(0,1) : 'A'}</span>
            </button>
            <ul class="dropdown-menu dropdown-menu-end shadow">
                <li class="px-3 py-2 border-bottom">
                    <div class="fw-semibold">${sessionScope.user.fullName}</div>
                    <div class="text-muted small">${sessionScope.user.email}</div>
                </li>
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/settings"><i class="bi bi-gear me-2"></i>Settings</a></li>
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/activity-logs"><i class="bi bi-activity me-2"></i>Activity Log</a></li>
                <li><hr class="dropdown-divider"></li>
                <li><a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/logout"><i class="bi bi-box-arrow-right me-2"></i>Log Out</a></li>
            </ul>
        </div>
    </div>
</header>
