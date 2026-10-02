<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="System Dashboard" />
<c:set var="pageHeading" value="Executive Dashboard" />
<c:set var="activePage" value="dashboard" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <!-- Notification messages -->
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> ${errorMessage}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.msg == 'decision_saved'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Human review decision successfully recorded and applied!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <!-- KPI Statistic Metric Cards -->
        <div class="row g-3 mb-4">
            <!-- 1. Total & Active Agents -->
            <div class="col-sm-6 col-xl-3">
                <div class="metric-card h-100">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="text-muted small fw-semibold text-uppercase">AI Virtual Agents</span>
                        <div class="metric-icon-box bg-primary-subtle text-primary">
                            <i class="bi bi-robot"></i>
                        </div>
                    </div>
                    <div class="d-flex align-items-baseline">
                        <h2 class="fw-bold mb-0">${stats.totalAgents}</h2>
                        <span class="badge bg-success-subtle text-success ms-2 small">
                            <i class="bi bi-circle-fill" style="font-size: 0.5rem;"></i> ${stats.activeAgents} Active
                        </span>
                    </div>
                    <div class="text-muted small mt-2">
                        <a href="${pageContext.request.contextPath}/agents" class="text-decoration-none">Manage Agent Org &rarr;</a>
                    </div>
                </div>
            </div>

            <!-- 2. Projects & Goals -->
            <div class="col-sm-6 col-xl-3">
                <div class="metric-card h-100">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="text-muted small fw-semibold text-uppercase">Strategic Goals</span>
                        <div class="metric-icon-box bg-info-subtle text-info">
                            <i class="bi bi-briefcase"></i>
                        </div>
                    </div>
                    <div class="d-flex align-items-baseline">
                        <h2 class="fw-bold mb-0">${stats.totalProjects}</h2>
                        <span class="text-muted small ms-2">Initiatives</span>
                    </div>
                    <div class="text-muted small mt-2">
                        <a href="${pageContext.request.contextPath}/projects" class="text-decoration-none">View Active Goals &rarr;</a>
                    </div>
                </div>
            </div>

            <!-- 3. Tasks Awaiting Review (Human-in-the-Loop) -->
            <div class="col-sm-6 col-xl-3">
                <div class="metric-card h-100 border-warning-subtle">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="text-warning small fw-bold text-uppercase">Awaiting Approval</span>
                        <div class="metric-icon-box bg-warning-subtle text-warning">
                            <i class="bi bi-clock-history"></i>
                        </div>
                    </div>
                    <div class="d-flex align-items-baseline">
                        <h2 class="fw-bold mb-0 text-warning">${stats.awaitingApprovalTasks}</h2>
                        <span class="text-muted small ms-2">Pending Review</span>
                    </div>
                    <div class="text-muted small mt-2">
                        <c:choose>
                            <c:when test="${stats.awaitingApprovalTasks > 0}">
                                <a href="${pageContext.request.contextPath}/approvals" class="btn btn-sm btn-warning py-0 px-2 fw-semibold" style="font-size: 0.75rem;">
                                    Review Now &rarr;
                                </a>
                            </c:when>
                            <c:otherwise>
                                <span class="text-success small"><i class="bi bi-check-all"></i> Queue is Clear</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <!-- 4. Budget & Cost Telemetry -->
            <div class="col-sm-6 col-xl-3">
                <div class="metric-card h-100">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span class="text-muted small fw-semibold text-uppercase">AI Cost &amp; Budget</span>
                        <div class="metric-icon-box bg-success-subtle text-success">
                            <i class="bi bi-currency-rupee"></i>
                        </div>
                    </div>
                    <div class="d-flex align-items-baseline">
                        <h3 class="fw-bold mb-0">₹<fmt:formatNumber value="${stats.totalCostUsed}" minFractionDigits="2" maxFractionDigits="2" /></h3>
                        <span class="text-muted small ms-2">/ ₹<fmt:formatNumber value="${stats.totalBudget}" minFractionDigits="0" maxFractionDigits="0" /></span>
                    </div>
                    <div class="progress mt-2" style="height: 6px;">
                        <div class="progress-bar ${stats.budgetUsagePercentage > 85 ? 'bg-danger' : (stats.budgetUsagePercentage > 60 ? 'bg-warning' : 'bg-success')}" 
                             role="progressbar" style="width: ${stats.budgetUsagePercentage}%"></div>
                    </div>
                    <div class="d-flex justify-content-between text-muted small mt-1" style="font-size: 0.7rem;">
                        <span>Used: ${stats.budgetUsagePercentage}%</span>
                        <span>Rem: ₹<fmt:formatNumber value="${stats.remainingBudget}" minFractionDigits="2" maxFractionDigits="2" /></span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Task Status Breakdown Row -->
        <div class="row g-3 mb-4">
            <div class="col-md-4">
                <div class="card-surface p-3 d-flex align-items-center justify-content-between">
                    <div>
                        <div class="text-muted small fw-semibold">Pending / Backlog Tasks</div>
                        <h4 class="fw-bold m-0 text-secondary">${stats.pendingTasks}</h4>
                    </div>
                    <span class="badge badge-status status-pending">Pending</span>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card-surface p-3 d-flex align-items-center justify-content-between">
                    <div>
                        <div class="text-muted small fw-semibold">In Progress / Assigned</div>
                        <h4 class="fw-bold m-0 text-primary">${stats.inProgressTasks}</h4>
                    </div>
                    <span class="badge badge-status status-in_progress">In Flight</span>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card-surface p-3 d-flex align-items-center justify-content-between">
                    <div>
                        <div class="text-muted small fw-semibold">Completed &amp; Approved</div>
                        <h4 class="fw-bold m-0 text-success">${stats.completedTasks}</h4>
                    </div>
                    <span class="badge badge-status status-completed">Completed</span>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <!-- Left Column: Active Strategic Projects & Pending Tasks -->
            <div class="col-lg-7">
                <!-- Strategic Projects Card -->
                <div class="card-surface p-4 mb-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h6 class="fw-bold m-0"><i class="bi bi-bullseye text-primary me-2"></i>Active Organizational Goals</h6>
                        <a href="${pageContext.request.contextPath}/projects?action=new" class="btn btn-sm btn-outline-primary">
                            <i class="bi bi-plus-lg me-1"></i> New Goal
                        </a>
                    </div>
                    
                    <c:forEach var="proj" items="${projects}">
                        <div class="p-3 mb-3 rounded-3 border bg-body-tertiary">
                            <div class="d-flex justify-content-between align-items-start mb-2">
                                <div>
                                    <h6 class="fw-bold mb-1">
                                        <a href="${pageContext.request.contextPath}/projects?action=view&id=${proj.projectId}" class="text-decoration-none">
                                            ${proj.name}
                                        </a>
                                    </h6>
                                    <p class="text-muted small mb-0">${proj.goal}</p>
                                </div>
                                <span class="badge bg-primary-subtle text-primary">${proj.status}</span>
                            </div>
                            
                            <div class="d-flex justify-content-between align-items-center text-muted small mt-2 mb-1" style="font-size: 0.78rem;">
                                <span>Progress (${proj.completedTasks}/${proj.totalTasks} tasks approved)</span>
                                <span class="fw-bold">${proj.progressPercentage}%</span>
                            </div>
                            <div class="progress" style="height: 8px;">
                                <div class="progress-bar bg-primary" role="progressbar" style="width: ${proj.progressPercentage}%"></div>
                            </div>
                        </div>
                    </c:forEach>
                </div>

                <!-- Recent Tasks Ready for Execution -->
                <div class="card-surface p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h6 class="fw-bold m-0"><i class="bi bi-lightning-charge text-warning me-2"></i>Tasks Ready to Orchestrate</h6>
                        <a href="${pageContext.request.contextPath}/tasks" class="btn btn-sm btn-outline-secondary">View Board &rarr;</a>
                    </div>

                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Task</th>
                                    <th>Assigned Agent</th>
                                    <th>Priority</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty stats.recentPendingTasks}">
                                        <c:forEach var="t" items="${stats.recentPendingTasks}" begin="0" end="4">
                                            <tr>
                                                <td>
                                                    <div class="fw-semibold text-truncate" style="max-width: 220px;">
                                                        <a href="${pageContext.request.contextPath}/tasks?action=view&id=${t.taskId}" class="text-decoration-none">
                                                            ${t.title}
                                                        </a>
                                                    </div>
                                                    <small class="text-muted">${t.projectName}</small>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${not empty t.assignedAgentName}">
                                                            <div class="d-flex align-items-center">
                                                                <span class="rounded-circle me-2 d-inline-block" style="width: 10px; height: 10px; background-color: ${t.assignedAgentAvatarColor};"></span>
                                                                <span class="small">${t.assignedAgentName}</span>
                                                            </div>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-secondary-subtle text-secondary">Unassigned</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <span class="badge priority-${t.priority.toLowerCase()} small">${t.priority}</span>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${not empty t.assignedAgentId}">
                                                            <a href="${pageContext.request.contextPath}/run-agent?taskId=${t.taskId}" class="btn btn-sm btn-primary py-1 px-2 fw-semibold">
                                                                <i class="bi bi-play-fill"></i> Run Agent
                                                            </a>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <a href="${pageContext.request.contextPath}/tasks?action=edit&id=${t.taskId}" class="btn btn-sm btn-outline-secondary py-1 px-2">
                                                                Assign Agent
                                                            </a>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="4" class="text-center text-muted py-3">No pending tasks waiting. Create one now!</td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- Right Column: Agent Budget Meters & Activity Logs Feed -->
            <div class="col-lg-5">
                <!-- Agent Cost Monitoring (Feature 8) -->
                <div class="card-surface p-4 mb-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h6 class="fw-bold m-0"><i class="bi bi-pie-chart text-success me-2"></i>Agent Budget Monitoring</h6>
                        <a href="${pageContext.request.contextPath}/agents" class="btn btn-sm btn-link p-0 text-decoration-none">Details &rarr;</a>
                    </div>

                    <div class="agent-budgets-list">
                        <c:forEach var="ag" items="${stats.topAgents}">
                            <div class="mb-3 p-2 rounded-2 border border-subtle">
                                <div class="d-flex justify-content-between align-items-center mb-1">
                                    <div class="d-flex align-items-center">
                                        <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                                             style="width: 24px; height: 24px; font-size: 0.7rem; background-color: ${ag.avatarColor};">
                                            ${ag.name.substring(0,1)}
                                        </div>
                                        <span class="small fw-semibold">${ag.name}</span>
                                    </div>
                                    <div class="small text-muted">
                                        ₹<fmt:formatNumber value="${ag.usedBudget}" minFractionDigits="2" maxFractionDigits="2" /> / ₹<fmt:formatNumber value="${ag.monthlyBudget}" minFractionDigits="0" maxFractionDigits="0" />
                                    </div>
                                </div>
                                <div class="progress" style="height: 6px;">
                                    <div class="progress-bar ${ag.budgetExceeded ? 'bg-danger' : (ag.budgetWarning ? 'bg-warning' : 'bg-success')}" 
                                         role="progressbar" style="width: ${ag.budgetUsagePercentage}%"></div>
                                </div>
                                <c:if test="${ag.budgetExceeded}">
                                    <small class="text-danger d-block mt-1" style="font-size: 0.7rem;">
                                        <i class="bi bi-shield-slash"></i> Budget Exceeded: AI runs blocked
                                    </small>
                                </c:if>
                            </div>
                        </c:forEach>
                    </div>
                </div>

                <!-- Recent Activities Feed (Feature 9) -->
                <div class="card-surface p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h6 class="fw-bold m-0"><i class="bi bi-clock-history text-info me-2"></i>Recent System Activities</h6>
                        <a href="${pageContext.request.contextPath}/activity-logs" class="btn btn-sm btn-link p-0 text-decoration-none">Full Audit Log &rarr;</a>
                    </div>

                    <div class="timeline-activity small">
                        <c:forEach var="act" items="${stats.recentActivities}">
                            <div class="d-flex mb-3 pb-2 border-bottom border-subtle align-items-start">
                                <div class="me-2 mt-1">
                                    <c:choose>
                                        <c:when test="${act.action.contains('Approved')}">
                                            <i class="bi bi-check-circle-fill text-success fs-6"></i>
                                        </c:when>
                                        <c:when test="${act.action.contains('Rejected')}">
                                            <i class="bi bi-x-circle-fill text-danger fs-6"></i>
                                        </c:when>
                                        <c:when test="${act.action.contains('Blocked')}">
                                            <i class="bi bi-slash-circle text-danger fs-6"></i>
                                        </c:when>
                                        <c:otherwise>
                                            <i class="bi bi-cpu-fill text-primary fs-6"></i>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="flex-grow-1">
                                    <div class="d-flex justify-content-between">
                                        <span class="fw-semibold text-primary">${act.action}</span>
                                        <span class="text-muted" style="font-size: 0.7rem;">
                                            <fmt:formatDate value="${act.createdAt}" pattern="hh:mm a" />
                                        </span>
                                    </div>
                                    <div class="text-muted" style="font-size: 0.8rem;">${act.details}</div>
                                    <c:if test="${act.cost > 0}">
                                        <span class="badge bg-secondary-subtle text-secondary" style="font-size: 0.65rem;">
                                            Cost: ₹<fmt:formatNumber value="${act.cost}" minFractionDigits="4" />
                                        </span>
                                    </c:if>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
