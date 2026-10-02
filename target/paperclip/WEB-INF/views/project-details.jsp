<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="${project.name} - Project Details" />
<c:set var="pageHeading" value="Project &amp; Goal Overview" />
<c:set var="activePage" value="projects" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <div class="mb-3">
            <a href="${pageContext.request.contextPath}/projects" class="text-decoration-none text-muted small">
                &larr; Back to Projects &amp; Goals
            </a>
        </div>

        <!-- Project Hero Card -->
        <div class="card-surface p-4 mb-4">
            <div class="d-flex flex-wrap justify-content-between align-items-start mb-3 gap-2">
                <div>
                    <span class="badge bg-primary-subtle text-primary mb-2">${project.status}</span>
                    <h3 class="fw-bold m-0">${project.name}</h3>
                </div>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/tasks?action=new&projectId=${project.projectId}" class="btn btn-primary btn-sm">
                        <i class="bi bi-plus-lg me-1"></i> Add Task
                    </a>
                    <a href="${pageContext.request.contextPath}/projects?action=edit&id=${project.projectId}" class="btn btn-outline-secondary btn-sm">
                        <i class="bi bi-pencil me-1"></i> Edit Project
                    </a>
                </div>
            </div>

            <!-- Core Goal Definition -->
            <div class="p-3 rounded-3 bg-body-tertiary border-start border-4 border-primary mb-3">
                <div class="text-primary small fw-bold text-uppercase mb-1">
                    <i class="bi bi-bullseye me-1"></i> Strategic Goal Definition
                </div>
                <h6 class="fw-semibold text-body m-0">${project.goal}</h6>
            </div>

            <c:if test="${not empty project.description}">
                <p class="text-muted small mb-4">${project.description}</p>
            </c:if>

            <!-- Metrics Row -->
            <div class="row g-3 pt-3 border-top">
                <div class="col-sm-6 col-md-3">
                    <div class="small text-muted">Total Tasks</div>
                    <h4 class="fw-bold m-0">${project.totalTasks}</h4>
                </div>
                <div class="col-sm-6 col-md-3">
                    <div class="small text-muted">Approved &amp; Completed</div>
                    <h4 class="fw-bold m-0 text-success">${project.completedTasks}</h4>
                </div>
                <div class="col-sm-6 col-md-3">
                    <div class="small text-muted">Awaiting Human Review</div>
                    <h4 class="fw-bold m-0 text-warning">${project.awaitingApprovalTasks}</h4>
                </div>
                <div class="col-sm-6 col-md-3">
                    <div class="small text-muted">Timeline</div>
                    <div class="fw-semibold small">
                        <fmt:formatDate value="${project.startDate}" pattern="MMM dd" /> &mdash; <fmt:formatDate value="${project.targetDate}" pattern="MMM dd, yyyy" />
                    </div>
                </div>
            </div>

            <div class="mt-3">
                <div class="d-flex justify-content-between text-muted small mb-1">
                    <span>Overall Goal Completion</span>
                    <span class="fw-bold text-primary">${project.progressPercentage}%</span>
                </div>
                <div class="progress" style="height: 8px;">
                    <div class="progress-bar bg-primary" role="progressbar" style="width: ${project.progressPercentage}%"></div>
                </div>
            </div>
        </div>

        <!-- Associated Tasks Table -->
        <div class="card-surface p-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h5 class="fw-bold m-0"><i class="bi bi-kanban-fill text-primary me-2"></i>Project Work Breakdown &amp; Tasks</h5>
                <a href="${pageContext.request.contextPath}/tasks?action=new&projectId=${project.projectId}" class="btn btn-sm btn-outline-primary">
                    <i class="bi bi-plus-lg me-1"></i> New Deliverable
                </a>
            </div>

            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Task Title</th>
                            <th>Assigned AI Agent</th>
                            <th>Priority</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty tasks}">
                                <c:forEach var="task" items="${tasks}">
                                    <tr>
                                        <td>
                                            <div class="fw-bold">
                                                <a href="${pageContext.request.contextPath}/tasks?action=view&id=${task.taskId}" class="text-decoration-none">
                                                    ${task.title}
                                                </a>
                                            </div>
                                            <small class="text-muted text-truncate d-inline-block" style="max-width: 320px;">
                                                ${task.description}
                                            </small>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty task.assignedAgentName}">
                                                    <div class="d-flex align-items-center">
                                                        <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                                                             style="width: 24px; height: 24px; font-size: 0.7rem; background-color: ${task.assignedAgentAvatarColor};">
                                                            ${task.assignedAgentName.substring(0,1)}
                                                        </div>
                                                        <div>
                                                            <div class="small fw-semibold">${task.assignedAgentName}</div>
                                                            <div class="text-muted" style="font-size: 0.7rem;">${task.assignedAgentRole}</div>
                                                        </div>
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-secondary-subtle text-secondary">Unassigned</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <span class="badge priority-${task.priority.toLowerCase()} small">${task.priority}</span>
                                        </td>
                                        <td>
                                            <span class="badge badge-status status-${task.status.toLowerCase()}">${task.status}</span>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${task.status == 'AWAITING_APPROVAL'}">
                                                    <a href="${pageContext.request.contextPath}/approvals" class="btn btn-sm btn-warning py-1 px-2 fw-semibold">
                                                        <i class="bi bi-clock-history"></i> Review
                                                    </a>
                                                </c:when>
                                                <c:when test="${task.status == 'COMPLETED'}">
                                                    <a href="${pageContext.request.contextPath}/task-result?taskId=${task.taskId}" class="btn btn-sm btn-outline-success py-1 px-2">
                                                        <i class="bi bi-file-earmark-check"></i> Output
                                                    </a>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:choose>
                                                        <c:when test="${not empty task.assignedAgentId}">
                                                            <a href="${pageContext.request.contextPath}/run-agent?taskId=${task.taskId}" class="btn btn-sm btn-primary py-1 px-2 fw-semibold">
                                                                <i class="bi bi-play-fill"></i> Run Agent
                                                            </a>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <a href="${pageContext.request.contextPath}/tasks?action=edit&id=${task.taskId}" class="btn btn-sm btn-outline-secondary py-1 px-2">
                                                                Assign
                                                            </a>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="5" class="text-center text-muted py-4">No tasks under this goal yet. Click "Add Task" to start breaking down deliverables!</td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
