<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="${agent.name} - Agent Details" />
<c:set var="pageHeading" value="Agent Profile &amp; Overview" />
<c:set var="activePage" value="agents" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <div class="mb-3">
            <a href="${pageContext.request.contextPath}/agents" class="text-decoration-none text-muted small">
                &larr; Back to AI Workforce
            </a>
        </div>

        <div class="row g-4">
            <!-- Left Profile Card -->
            <div class="col-lg-4">
                <div class="card-surface p-4 mb-4">
                    <div class="text-center mb-3">
                        <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold mx-auto mb-2 shadow" 
                             style="width: 64px; height: 64px; font-size: 1.75rem; background-color: ${agent.avatarColor};">
                            ${agent.name.substring(0,1)}
                        </div>
                        <h5 class="fw-bold mb-1">${agent.name}</h5>
                        <span class="badge bg-primary-subtle text-primary">${agent.role}</span>
                        <div class="mt-2">
                            <span class="badge ${agent.status == 'ACTIVE' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'} rounded-pill">
                                ${agent.status}
                            </span>
                        </div>
                    </div>

                    <p class="text-muted small text-center mb-4">
                        ${agent.description}
                    </p>

                    <div class="border-top pt-3 small">
                        <div class="d-flex justify-content-between py-1 text-muted">
                            <span>Intelligence Engine:</span>
                            <span class="fw-semibold text-body">${agent.aiProvider}</span>
                        </div>
                        <div class="d-flex justify-content-between py-1 text-muted">
                            <span>Capability Tier:</span>
                            <span class="fw-semibold text-primary font-monospace">${agent.aiModel}</span>
                        </div>
                        <div class="d-flex justify-content-between py-1 text-muted">
                            <span>Reports To:</span>
                            <span class="fw-semibold text-body">${not empty agent.parentAgentName ? agent.parentAgentName : 'None (Top Level)'}</span>
                        </div>
                        <div class="d-flex justify-content-between py-1 text-muted">
                            <span>Created:</span>
                            <span class="fw-semibold text-body"><fmt:formatDate value="${agent.createdAt}" pattern="MMM dd, yyyy" /></span>
                        </div>
                    </div>

                    <div class="mt-4 pt-3 border-top d-grid gap-2">
                        <a href="${pageContext.request.contextPath}/agents?action=edit&id=${agent.agentId}" class="btn btn-outline-primary btn-sm">
                            <i class="bi bi-pencil me-1"></i> Edit Agent Profile
                        </a>
                        <a href="${pageContext.request.contextPath}/agents?action=reset-budget&id=${agent.agentId}" class="btn btn-outline-secondary btn-sm" onclick="return confirm('Reset budget for this agent?');">
                            <i class="bi bi-arrow-counterclockwise me-1"></i> Reset Used Budget
                        </a>
                    </div>
                </div>

                <!-- Budget Consumption Meter Card -->
                <div class="card-surface p-4">
                    <h6 class="fw-bold mb-3"><i class="bi bi-speedometer2 text-warning me-2"></i>Budget &amp; Usage Overview</h6>
                    
                    <div class="d-flex justify-content-between align-items-baseline mb-2">
                        <span class="text-muted small">Consumed Budget:</span>
                        <h4 class="fw-bold m-0 text-primary">₹<fmt:formatNumber value="${agent.usedBudget}" minFractionDigits="2" /></h4>
                    </div>

                    <div class="progress mb-2" style="height: 10px;">
                        <div class="progress-bar ${agent.budgetExceeded ? 'bg-danger' : (agent.budgetWarning ? 'bg-warning' : 'bg-success')}" 
                             role="progressbar" style="width: ${agent.budgetUsagePercentage}%"></div>
                    </div>

                    <div class="d-flex justify-content-between text-muted small mb-3" style="font-size: 0.75rem;">
                        <span>Usage: ${agent.budgetUsagePercentage}%</span>
                        <span>Monthly Limit: ₹<fmt:formatNumber value="${agent.monthlyBudget}" minFractionDigits="0"/></span>
                    </div>

                    <div class="p-2 rounded-2 bg-body-tertiary small">
                        <div class="d-flex justify-content-between text-muted">
                            <span>Remaining Balance:</span>
                            <span class="fw-bold text-success">₹<fmt:formatNumber value="${agent.remainingBudget}" minFractionDigits="2"/></span>
                        </div>
                    </div>

                    <c:if test="${agent.budgetExceeded}">
                        <div class="alert alert-danger p-2 small mt-3 mb-0">
                            <i class="bi bi-exclamation-triangle-fill me-1"></i> <strong>Budget Exhausted!</strong> Further task runs are suspended until budget is increased or reset.
                        </div>
                    </c:if>
                </div>
            </div>

            <!-- Right Column: Assigned Tasks & Execution Logs -->
            <div class="col-lg-8">
                <!-- System Prompt Instructions -->
                <div class="card-surface p-4 mb-4">
                    <h6 class="fw-bold mb-2"><i class="bi bi-card-text text-info me-2"></i>Instructions &amp; Working Style</h6>
                    <pre class="bg-body-tertiary p-3 rounded-2 text-muted small m-0" style="white-space: pre-wrap; font-family: var(--font-sans);">${agent.systemPrompt}</pre>
                </div>

                <!-- Assigned Tasks Table -->
                <div class="card-surface p-4 mb-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h6 class="fw-bold m-0"><i class="bi bi-kanban text-primary me-2"></i>Assigned Tasks (${agentTasks.size()})</h6>
                        <a href="${pageContext.request.contextPath}/tasks?action=new" class="btn btn-sm btn-outline-primary">
                            <i class="bi bi-plus-lg me-1"></i> Assign New Task
                        </a>
                    </div>

                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Task</th>
                                    <th>Project</th>
                                    <th>Priority</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty agentTasks}">
                                        <c:forEach var="task" items="${agentTasks}">
                                            <tr>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/tasks?action=view&id=${task.taskId}" class="fw-semibold text-decoration-none">
                                                        ${task.title}
                                                    </a>
                                                </td>
                                                <td><small class="text-muted">${task.projectName}</small></td>
                                                <td><span class="badge priority-${task.priority.toLowerCase()} small">${task.priority}</span></td>
                                                <td><span class="badge badge-status status-${task.status.toLowerCase()}">${task.status}</span></td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${task.status == 'AWAITING_APPROVAL'}">
                                                            <a href="${pageContext.request.contextPath}/approvals" class="btn btn-sm btn-warning py-0 px-2 small">Review</a>
                                                        </c:when>
                                                        <c:when test="${task.status == 'COMPLETED'}">
                                                            <a href="${pageContext.request.contextPath}/task-result?taskId=${task.taskId}" class="btn btn-sm btn-outline-success py-0 px-2 small">Result</a>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <a href="${pageContext.request.contextPath}/run-agent?taskId=${task.taskId}" class="btn btn-sm btn-primary py-0 px-2 small">
                                                                <i class="bi bi-play-fill"></i> Run
                                                            </a>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="5" class="text-center text-muted py-3">No tasks currently assigned to this agent.</td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- Execution Audit Logs -->
                <div class="card-surface p-4">
                    <h6 class="fw-bold mb-3"><i class="bi bi-clock-history text-secondary me-2"></i>Agent Activity History</h6>
                    <div class="table-responsive">
                        <table class="table table-sm table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Action</th>
                                    <th>Status</th>
                                    <th>Details</th>
                                    <th>Cost</th>
                                    <th>Timestamp</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty activities}">
                                        <c:forEach var="act" items="${activities}">
                                            <tr>
                                                <td class="fw-semibold text-primary small">${act.action}</td>
                                                <td><span class="badge bg-body-secondary text-body small">${act.status}</span></td>
                                                <td class="small text-muted">${act.details}</td>
                                                <td class="small">₹<fmt:formatNumber value="${act.cost}" minFractionDigits="4"/></td>
                                                <td class="small text-muted"><fmt:formatDate value="${act.createdAt}" pattern="MMM dd, hh:mm a" /></td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="5" class="text-center text-muted py-2">No activity logged yet.</td>
                                        </tr>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
