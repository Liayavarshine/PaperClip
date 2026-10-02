<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="Task Board &amp; Orchestration" />
<c:set var="pageHeading" value="AI Agent Task Board" />
<c:set var="activePage" value="tasks" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <!-- Toast / Alerts -->
        <c:if test="${param.msg == 'saved'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Task saved successfully!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.msg == 'task_deleted'}">
            <div class="alert alert-warning alert-dismissible fade show" role="alert">
                <i class="bi bi-trash-fill me-2"></i> Task deleted.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'budget_exceeded'}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="bi bi-shield-slash-fill me-2"></i> <strong>Execution Halted:</strong> The assigned agent has exceeded their monthly budget! Increase the agent's budget or reset usage to continue.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
            <div>
                <h4 class="fw-bold m-0">Task Board &amp; AI Execution</h4>
                <p class="text-muted small m-0">Assign tasks to AI personas, trigger automated generation, and review results.</p>
            </div>
            <div>
                <a href="${pageContext.request.contextPath}/tasks?action=new" class="btn btn-primary fw-semibold">
                    <i class="bi bi-plus-lg me-1"></i> Create Task
                </a>
            </div>
        </div>

        <!-- Filter Card -->
        <div class="card-surface p-3 mb-4">
            <form action="${pageContext.request.contextPath}/tasks" method="GET" class="row g-2 align-items-center">
                <div class="col-md-3">
                    <label class="form-label small text-muted mb-1">Filter by Project</label>
                    <select class="form-select form-select-sm" name="projectId">
                        <option value="">-- All Projects --</option>
                        <c:forEach var="p" items="${projects}">
                            <option value="${p.projectId}" ${selectedProject == p.projectId ? 'selected' : ''}>${p.name}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label small text-muted mb-1">Filter by Status</label>
                    <select class="form-select form-select-sm" name="status">
                        <option value="ALL">-- All Statuses --</option>
                        <option value="PENDING" ${selectedStatus == 'PENDING' ? 'selected' : ''}>PENDING</option>
                        <option value="ASSIGNED" ${selectedStatus == 'ASSIGNED' ? 'selected' : ''}>ASSIGNED</option>
                        <option value="IN_PROGRESS" ${selectedStatus == 'IN_PROGRESS' ? 'selected' : ''}>IN_PROGRESS</option>
                        <option value="AWAITING_APPROVAL" ${selectedStatus == 'AWAITING_APPROVAL' ? 'selected' : ''}>AWAITING_APPROVAL</option>
                        <option value="COMPLETED" ${selectedStatus == 'COMPLETED' ? 'selected' : ''}>COMPLETED</option>
                        <option value="REJECTED" ${selectedStatus == 'REJECTED' ? 'selected' : ''}>REJECTED</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label small text-muted mb-1">Filter by Agent</label>
                    <select class="form-select form-select-sm" name="agentId">
                        <option value="">-- All Agents --</option>
                        <c:forEach var="a" items="${agents}">
                            <option value="${a.agentId}" ${selectedAgent == a.agentId ? 'selected' : ''}>${a.name}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-3 d-flex align-items-end gap-2 mt-auto">
                    <button type="submit" class="btn btn-sm btn-primary flex-grow-1">
                        <i class="bi bi-funnel-fill me-1"></i> Apply Filter
                    </button>
                    <a href="${pageContext.request.contextPath}/tasks" class="btn btn-sm btn-outline-secondary">Reset</a>
                </div>
            </form>
        </div>

        <!-- Tasks Table -->
        <div class="card-surface p-4 shadow-sm">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th style="width: 50px;">#</th>
                            <th>Task Title</th>
                            <th>Project Goal</th>
                            <th>Assigned AI Agent</th>
                            <th>Priority</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty tasks}">
                                <c:forEach var="t" items="${tasks}">
                                    <tr>
                                        <td class="text-muted small">${t.taskId}</td>
                                        <td>
                                            <div class="fw-bold">
                                                <a href="${pageContext.request.contextPath}/tasks?action=view&id=${t.taskId}" class="text-decoration-none">
                                                    ${t.title}
                                                </a>
                                            </div>
                                            <small class="text-muted text-truncate d-inline-block" style="max-width: 280px;">${t.description}</small>
                                        </td>
                                        <td>
                                            <span class="badge bg-body-secondary text-body small">${t.projectName}</span>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty t.assignedAgentName}">
                                                    <div class="d-flex align-items-center">
                                                        <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                                                             style="width: 26px; height: 26px; font-size: 0.72rem; background-color: ${t.assignedAgentAvatarColor};">
                                                            ${t.assignedAgentName.substring(0,1)}
                                                        </div>
                                                        <div>
                                                            <div class="small fw-semibold">${t.assignedAgentName}</div>
                                                            <div class="text-muted" style="font-size: 0.7rem;">${t.assignedAgentRole}</div>
                                                        </div>
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-secondary-subtle text-secondary small">Unassigned</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <span class="badge priority-${t.priority.toLowerCase()} small">${t.priority}</span>
                                        </td>
                                        <td>
                                            <span class="badge badge-status status-${t.status.toLowerCase()}">${t.status}</span>
                                        </td>
                                        <td>
                                            <div class="d-flex align-items-center gap-1">
                                                <c:choose>
                                                    <c:when test="${t.status == 'AWAITING_APPROVAL'}">
                                                        <a href="${pageContext.request.contextPath}/approvals" class="btn btn-sm btn-warning py-1 px-2 fw-semibold" title="Awaiting human approval">
                                                            <i class="bi bi-clock-history"></i> Review
                                                        </a>
                                                    </c:when>
                                                    <c:when test="${t.status == 'COMPLETED'}">
                                                        <a href="${pageContext.request.contextPath}/task-result?taskId=${t.taskId}" class="btn btn-sm btn-outline-success py-1 px-2" title="View final result">
                                                            <i class="bi bi-file-earmark-check"></i> Output
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:choose>
                                                            <c:when test="${not empty t.assignedAgentId}">
                                                                <a href="${pageContext.request.contextPath}/run-agent?taskId=${t.taskId}" class="btn btn-sm btn-primary py-1 px-2 fw-semibold" title="Execute AI Agent">
                                                                    <i class="bi bi-play-fill"></i> Run Agent
                                                                </a>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <a href="${pageContext.request.contextPath}/tasks?action=edit&id=${t.taskId}" class="btn btn-sm btn-outline-secondary py-1 px-2" title="Assign agent">
                                                                    Assign
                                                                </a>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:otherwise>
                                                </c:choose>

                                                <div class="dropdown">
                                                    <button class="btn btn-sm btn-link text-muted p-0 px-1" type="button" data-bs-toggle="dropdown">
                                                        <i class="bi bi-three-dots-vertical"></i>
                                                    </button>
                                                    <ul class="dropdown-menu dropdown-menu-end shadow">
                                                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/tasks?action=view&id=${t.taskId}"><i class="bi bi-eye me-2"></i>View Details</a></li>
                                                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/tasks?action=edit&id=${t.taskId}"><i class="bi bi-pencil me-2"></i>Edit Task</a></li>
                                                        <c:if test="${not empty t.latestResultId}">
                                                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/task-result?resultId=${t.latestResultId}"><i class="bi bi-file-text me-2"></i>Latest AI Output</a></li>
                                                        </c:if>
                                                        <li><hr class="dropdown-divider"></li>
                                                        <li><a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/tasks?action=delete&id=${t.taskId}" onclick="return confirm('Delete task ${t.title}?');"><i class="bi bi-trash me-2"></i>Delete</a></li>
                                                    </ul>
                                                </div>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="7" class="text-center text-muted py-5">
                                        <i class="bi bi-kanban fs-2 d-block text-secondary mb-2"></i>
                                        No tasks found matching your criteria.
                                    </td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
