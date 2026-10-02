<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="Human Approvals &amp; Review" />
<c:set var="pageHeading" value="Human-in-the-Loop Governance" />
<c:set var="activePage" value="approvals" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <!-- Toast / Alerts -->
        <c:if test="${param.msg == 'review_recorded' || param.msg == 'decision_saved'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Review decision recorded and task status updated!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
            <div>
                <h4 class="fw-bold m-0">Human-in-the-Loop Review Queue</h4>
                <p class="text-muted small m-0">AI outputs never become final without human administrative sign-off.</p>
            </div>
        </div>

        <!-- Navigation Tabs: Review Queue vs History -->
        <ul class="nav nav-pills mb-4" id="approvalTabs" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link active fw-semibold" id="queue-tab" data-bs-toggle="pill" data-bs-target="#queue-pane" type="button" role="tab">
                    <i class="bi bi-inbox-fill me-1"></i> Awaiting Review Queue (${pendingTasks.size()})
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link fw-semibold" id="history-tab" data-bs-toggle="pill" data-bs-target="#history-pane" type="button" role="tab">
                    <i class="bi bi-archive-fill me-1"></i> Governance History (${history.size()})
                </button>
            </li>
        </ul>

        <div class="tab-content" id="approvalTabsContent">
            <!-- TAB 1: Pending Queue -->
            <div class="tab-pane fade show active" id="queue-pane" role="tabpanel">
                <c:choose>
                    <c:when test="${not empty pendingTasks}">
                        <div class="row g-4">
                            <c:forEach var="task" items="${pendingTasks}">
                                <div class="col-lg-6">
                                    <div class="card-surface p-4 h-100 d-flex flex-column justify-content-between">
                                        <div>
                                            <div class="d-flex justify-content-between align-items-start mb-2">
                                                <span class="badge priority-${task.priority.toLowerCase()}">${task.priority} Priority</span>
                                                <span class="badge bg-warning-subtle text-warning">Awaiting Approval</span>
                                            </div>

                                            <h5 class="fw-bold mb-1">
                                                <a href="${pageContext.request.contextPath}/tasks?action=view&id=${task.taskId}" class="text-decoration-none">
                                                    ${task.title}
                                                </a>
                                            </h5>
                                            <div class="text-muted small mb-2">Project: <strong>${task.projectName}</strong></div>

                                            <div class="d-flex align-items-center mb-3 p-2 rounded-2 bg-body-tertiary">
                                                <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                                                     style="width: 28px; height: 28px; font-size: 0.75rem; background-color: ${task.assignedAgentAvatarColor};">
                                                    ${task.assignedAgentName.substring(0,1)}
                                                </div>
                                                <div>
                                                    <div class="small fw-semibold">${task.assignedAgentName}</div>
                                                    <div class="text-muted" style="font-size: 0.7rem;">${task.assignedAgentRole}</div>
                                                </div>
                                                <div class="ms-auto">
                                                    <c:if test="${not empty task.latestResultId}">
                                                        <a href="${pageContext.request.contextPath}/task-result?resultId=${task.latestResultId}" class="btn btn-sm btn-outline-primary py-0 px-2" style="font-size: 0.75rem;">
                                                            Inspect AI Output &rarr;
                                                        </a>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- Review Decision Form -->
                                        <div class="pt-3 border-top">
                                            <form action="${pageContext.request.contextPath}/approvals" method="POST">
                                                <input type="hidden" name="taskId" value="${task.taskId}">
                                                <input type="hidden" name="resultId" value="${task.latestResultId}">

                                                <div class="mb-3">
                                                    <label class="form-label small fw-semibold" for="comments-${task.taskId}">Feedback / Decision Comments</label>
                                                    <textarea class="form-control form-control-sm" id="comments-${task.taskId}" name="comments" rows="2" 
                                                              placeholder="Optional notes or rejection reasons..."></textarea>
                                                </div>

                                                <div class="d-flex gap-2">
                                                    <button type="submit" name="decision" value="APPROVE" class="btn btn-success btn-sm flex-grow-1 fw-semibold">
                                                        <i class="bi bi-check2-circle me-1"></i> Approve
                                                    </button>
                                                    <button type="submit" name="decision" value="REJECT" class="btn btn-outline-danger btn-sm flex-grow-1 fw-semibold">
                                                        <i class="bi bi-x-circle me-1"></i> Reject (Rework)
                                                    </button>
                                                </div>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="card-surface p-5 text-center">
                            <i class="bi bi-check2-all fs-1 text-success d-block mb-2"></i>
                            <h5 class="fw-bold">All Caught Up!</h5>
                            <p class="text-muted small m-0">No tasks currently awaiting human review. Run AI agents from the Task Board to generate new deliverables.</p>
                            <div class="mt-3">
                                <a href="${pageContext.request.contextPath}/tasks" class="btn btn-primary btn-sm">Go to Task Board &rarr;</a>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- TAB 2: Governance History -->
            <div class="tab-pane fade" id="history-pane" role="tabpanel">
                <div class="card-surface p-4">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>Task Title</th>
                                    <th>Agent Persona</th>
                                    <th>Review Decision</th>
                                    <th>Reviewer</th>
                                    <th>Feedback / Comments</th>
                                    <th>Timestamp</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty history}">
                                        <c:forEach var="app" items="${history}">
                                            <tr>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/tasks?action=view&id=${app.taskId}" class="fw-semibold text-decoration-none">
                                                        ${app.taskTitle}
                                                    </a>
                                                </td>
                                                <td>
                                                    <span class="small text-muted">${app.agentName} (${app.agentRole})</span>
                                                </td>
                                                <td>
                                                    <span class="badge ${app.action == 'APPROVED' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'} rounded-pill">
                                                        ${app.action}
                                                    </span>
                                                </td>
                                                <td class="small fw-semibold">${not empty app.reviewerName ? app.reviewerName : 'Administrator'}</td>
                                                <td class="small text-muted" style="max-width: 250px;">
                                                    ${not empty app.feedbackComments ? app.feedbackComments : '&mdash;'}
                                                </td>
                                                <td class="small text-muted">
                                                    <fmt:formatDate value="${app.createdAt}" pattern="MMM dd, hh:mm a" />
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <tr>
                                            <td colspan="6" class="text-center text-muted py-4">No review records yet.</td>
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
