<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="${task.title} - Task Details" />
<c:set var="pageHeading" value="Task Specification &amp; Execution" />
<c:set var="activePage" value="tasks" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <div class="mb-3">
            <a href="${pageContext.request.contextPath}/tasks" class="text-decoration-none text-muted small">
                &larr; Back to Task Board
            </a>
        </div>

        <!-- Alert messages -->
        <c:if test="${param.error == 'budget_exceeded'}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="bi bi-shield-slash-fill me-2 fs-5"></i>
                <strong>Execution Blocked!</strong> Agent <strong>${task.assignedAgentName}</strong> has exceeded their monthly budget (₹<fmt:formatNumber value="${task.assignedAgentUsedBudget}" minFractionDigits="2"/> / ₹<fmt:formatNumber value="${task.assignedAgentMonthlyBudget}" minFractionDigits="0"/>).
                Increase the budget or reset usage to continue.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row g-4">
            <!-- Left Column: Task Overview -->
            <div class="col-lg-8">
                <div class="card-surface p-4 mb-4">
                    <div class="d-flex justify-content-between align-items-start mb-3">
                        <div class="d-flex gap-2">
                            <span class="badge priority-${task.priority.toLowerCase()}">${task.priority} Priority</span>
                            <span class="badge badge-status status-${task.status.toLowerCase()}">${task.status}</span>
                        </div>
                        <div class="d-flex gap-2">
                            <a href="${pageContext.request.contextPath}/tasks?action=edit&id=${task.taskId}" class="btn btn-sm btn-outline-secondary">
                                <i class="bi bi-pencil me-1"></i> Edit Task
                            </a>
                        </div>
                    </div>

                    <h4 class="fw-bold mb-3">${task.title}</h4>

                    <div class="mb-4">
                        <h6 class="fw-bold text-muted small text-uppercase mb-2">Detailed Task Instructions</h6>
                        <div class="p-3 rounded-2 bg-body-tertiary border text-body" style="white-space: pre-wrap; font-size: 0.95rem; line-height: 1.6;">
                            ${task.description}
                        </div>
                    </div>

                    <!-- Associated Project Card -->
                    <div class="p-3 rounded-2 border bg-body-tertiary mb-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <small class="text-muted text-uppercase fw-semibold" style="font-size: 0.7rem;">Parent Project / Goal</small>
                                <h6 class="fw-bold m-0 mt-1">
                                    <a href="${pageContext.request.contextPath}/projects?action=view&id=${task.projectId}" class="text-decoration-none">
                                        ${task.projectName}
                                    </a>
                                </h6>
                                <p class="text-muted small m-0 mt-1">${task.projectGoal}</p>
                            </div>
                            <span class="badge bg-primary-subtle text-primary">Project Goal</span>
                        </div>
                    </div>

                    <!-- Execution Trigger Box -->
                    <div class="p-4 rounded-3 border border-primary bg-primary-subtle d-flex flex-wrap justify-content-between align-items-center gap-3">
                        <div>
                            <h6 class="fw-bold text-primary mb-1">
                                <i class="bi bi-cpu me-1"></i> AI Agent Orchestration Trigger
                            </h6>
                            <small class="text-muted">
                                <c:choose>
                                    <c:when test="${not empty task.assignedAgentName}">
                                        Assigned to <strong>${task.assignedAgentName}</strong> (${task.assignedAgentRole})
                                    </c:when>
                                    <c:otherwise>
                                        No agent assigned yet. Please assign an agent to run AI execution.
                                    </c:otherwise>
                                </c:choose>
                            </small>
                        </div>
                        <div>
                            <c:choose>
                                <c:when test="${not empty task.assignedAgentId}">
                                    <a href="${pageContext.request.contextPath}/run-agent?taskId=${task.taskId}" class="btn btn-primary fw-semibold px-3 shadow-sm">
                                        <i class="bi bi-play-fill me-1"></i> Run AI Agent Now
                                    </a>
                                </c:when>
                                <c:otherwise>
                                    <a href="${pageContext.request.contextPath}/tasks?action=edit&id=${task.taskId}" class="btn btn-outline-primary fw-semibold">
                                        Assign AI Agent
                                    </a>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>

                <!-- Latest AI Generation Output (If exists) -->
                <c:if test="${not empty latestResult}">
                    <div class="card-surface p-4">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h5 class="fw-bold m-0"><i class="bi bi-file-earmark-code text-primary me-2"></i>Latest AI Generated Solution</h5>
                            <a href="${pageContext.request.contextPath}/task-result?resultId=${latestResult.resultId}" class="btn btn-sm btn-outline-primary">
                                Full Result View &rarr;
                            </a>
                        </div>

                        <div class="p-3 mb-3 rounded-2 bg-body-tertiary small d-flex justify-content-between text-muted">
                            <span><i class="bi bi-cpu me-1"></i>Model: <strong>${latestResult.aiModelUsed}</strong></span>
                            <span><i class="bi bi-hash me-1"></i>Tokens: <strong>${latestResult.tokensUsed}</strong></span>
                            <span><i class="bi bi-currency-rupee me-1"></i>Cost: <strong>₹<fmt:formatNumber value="${latestResult.executionCost}" minFractionDigits="4"/></strong></span>
                            <span><i class="bi bi-calendar3 me-1"></i>Generated: <fmt:formatDate value="${latestResult.createdAt}" pattern="MMM dd, hh:mm a" /></span>
                        </div>

                        <div class="render-markdown" data-raw="${latestResult.resultContent}">
                            <!-- Rendered by JS Markdown Engine -->
                        </div>
                    </div>
                </c:if>
            </div>

            <!-- Right Column: Assigned Agent Persona & Telemetry -->
            <div class="col-lg-4">
                <c:choose>
                    <c:when test="${not empty task.assignedAgentName}">
                        <!-- Agent Persona Card -->
                        <div class="card-surface p-4 mb-4">
                            <h6 class="fw-bold mb-3"><i class="bi bi-robot text-primary me-2"></i>Assigned Persona</h6>
                            <div class="d-flex align-items-center mb-3">
                                <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-3 shadow" 
                                     style="width: 48px; height: 48px; font-size: 1.25rem; background-color: ${task.assignedAgentAvatarColor};">
                                    ${task.assignedAgentName.substring(0,1)}
                                </div>
                                <div>
                                    <h6 class="fw-bold m-0">${task.assignedAgentName}</h6>
                                    <span class="badge bg-secondary-subtle text-secondary small">${task.assignedAgentRole}</span>
                                </div>
                            </div>

                            <!-- Budget Status Check -->
                            <div class="mb-3">
                                <div class="d-flex justify-content-between text-muted small mb-1">
                                    <span>Monthly Budget Usage</span>
                                    <span>₹<fmt:formatNumber value="${task.assignedAgentUsedBudget}" minFractionDigits="2"/> / ₹<fmt:formatNumber value="${task.assignedAgentMonthlyBudget}" minFractionDigits="0"/></span>
                                </div>
                                <div class="progress" style="height: 6px;">
                                    <div class="progress-bar ${task.assignedAgentBudgetExceeded ? 'bg-danger' : 'bg-success'}" 
                                         role="progressbar" style="width: ${(task.assignedAgentUsedBudget / task.assignedAgentMonthlyBudget) * 100}%"></div>
                                </div>
                                <c:if test="${task.assignedAgentBudgetExceeded}">
                                    <small class="text-danger fw-semibold d-block mt-1">
                                        <i class="bi bi-exclamation-triangle"></i> Budget Exceeded
                                    </small>
                                </c:if>
                            </div>

                            <a href="${pageContext.request.contextPath}/agents?action=view&id=${task.assignedAgentId}" class="btn btn-outline-secondary btn-sm w-100">
                                View Agent Full Profile &rarr;
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="card-surface p-4 mb-4 text-center">
                            <i class="bi bi-person-x fs-1 text-muted d-block mb-2"></i>
                            <h6 class="fw-bold mb-1">No Agent Assigned</h6>
                            <p class="text-muted small mb-3">Assign an AI specialist to execute this task deliverable.</p>
                            <a href="${pageContext.request.contextPath}/tasks?action=edit&id=${task.taskId}" class="btn btn-primary btn-sm">
                                Assign Agent Persona
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>

                <!-- Execution Attempts History -->
                <div class="card-surface p-4">
                    <h6 class="fw-bold mb-3"><i class="bi bi-clock-history text-secondary me-2"></i>Execution History (${allResults.size()})</h6>
                    <c:choose>
                        <c:when test="${not empty allResults}">
                            <div class="list-group list-group-flush">
                                <c:forEach var="res" items="${allResults}">
                                    <a href="${pageContext.request.contextPath}/task-result?resultId=${res.resultId}" class="list-group-item list-group-item-action px-0 py-2 border-bottom">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <span class="fw-semibold small text-primary">Run #${res.resultId}</span>
                                            <span class="text-muted" style="font-size: 0.72rem;">
                                                <fmt:formatDate value="${res.createdAt}" pattern="MMM dd, hh:mm a" />
                                            </span>
                                        </div>
                                        <div class="d-flex justify-content-between text-muted" style="font-size: 0.75rem;">
                                            <span>Tokens: ${res.tokensUsed}</span>
                                            <span>Cost: ₹<fmt:formatNumber value="${res.executionCost}" minFractionDigits="4"/></span>
                                        </div>
                                    </a>
                                </c:forEach>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <p class="text-muted small m-0">No execution runs recorded yet. Click "Run AI Agent Now" to generate a solution!</p>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
