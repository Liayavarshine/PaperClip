<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="Activity Logs &amp; Audit Trail" />
<c:set var="pageHeading" value="System Activity &amp; Audit Telemetry" />
<c:set var="activePage" value="activities" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
            <div>
                <h4 class="fw-bold m-0">Activity Logs &amp; Telemetry</h4>
                <p class="text-muted small m-0">Full audit trail of AI agent executions, human reviews, budget limits, and status transitions.</p>
            </div>
        </div>

        <!-- Filter Bar -->
        <div class="card-surface p-3 mb-4">
            <form action="${pageContext.request.contextPath}/activity-logs" method="GET" class="row g-2 align-items-center">
                <div class="col-md-4">
                    <label class="form-label small text-muted mb-1">Filter by Agent</label>
                    <select class="form-select form-select-sm" name="agentId">
                        <option value="">-- All AI Agents --</option>
                        <c:forEach var="a" items="${agents}">
                            <option value="${a.agentId}" ${selectedAgent == a.agentId ? 'selected' : ''}>${a.name} (${a.role})</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-4">
                    <label class="form-label small text-muted mb-1">Filter by Status</label>
                    <select class="form-select form-select-sm" name="status">
                        <option value="ALL">-- All Statuses --</option>
                        <option value="Success" ${selectedStatus == 'Success' ? 'selected' : ''}>Success</option>
                        <option value="Approved" ${selectedStatus == 'Approved' ? 'selected' : ''}>Approved</option>
                        <option value="Rejected" ${selectedStatus == 'Rejected' ? 'selected' : ''}>Rejected</option>
                        <option value="Blocked" ${selectedStatus == 'Blocked' ? 'selected' : ''}>Blocked (Budget Exceeded)</option>
                        <option value="Failed" ${selectedStatus == 'Failed' ? 'selected' : ''}>Failed</option>
                    </select>
                </div>
                <div class="col-md-4 d-flex align-items-end gap-2 mt-auto">
                    <button type="submit" class="btn btn-sm btn-primary flex-grow-1">
                        <i class="bi bi-funnel-fill me-1"></i> Filter Logs
                    </button>
                    <a href="${pageContext.request.contextPath}/activity-logs" class="btn btn-sm btn-outline-secondary">Reset</a>
                </div>
            </form>
        </div>

        <!-- Logs Table -->
        <div class="card-surface p-4 shadow-sm">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Agent</th>
                            <th>Associated Task</th>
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
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty act.agentName}">
                                                    <div class="d-flex align-items-center">
                                                        <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                                                             style="width: 26px; height: 26px; font-size: 0.72rem; background-color: ${act.agentAvatarColor};">
                                                            ${act.agentName.substring(0,1)}
                                                        </div>
                                                        <div>
                                                            <div class="small fw-semibold">${act.agentName}</div>
                                                            <div class="text-muted" style="font-size: 0.7rem;">${act.agentRole}</div>
                                                        </div>
                                                    </div>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-secondary-subtle text-secondary small">System</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty act.taskTitle}">
                                                    <a href="${pageContext.request.contextPath}/tasks?action=view&id=${act.taskId}" class="small fw-semibold text-decoration-none">
                                                        ${act.taskTitle}
                                                    </a>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-muted small">&mdash;</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="small fw-semibold text-primary">${act.action}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${act.status == 'Success' || act.status == 'Approved'}">
                                                    <span class="badge bg-success-subtle text-success">${act.status}</span>
                                                </c:when>
                                                <c:when test="${act.status == 'Rejected'}">
                                                    <span class="badge bg-danger-subtle text-danger">${act.status}</span>
                                                </c:when>
                                                <c:when test="${act.status == 'Blocked'}">
                                                    <span class="badge bg-warning-subtle text-warning">${act.status}</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-body-secondary text-body">${act.status}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="small text-muted" style="max-width: 320px;">${act.details}</td>
                                        <td class="small fw-semibold">
                                            <c:choose>
                                                <c:when test="${act.cost > 0}">
                                                    <span class="text-success">₹<fmt:formatNumber value="${act.cost}" minFractionDigits="4"/></span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-muted">&mdash;</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="small text-muted">
                                            <fmt:formatDate value="${act.createdAt}" pattern="MMM dd, hh:mm a" />
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="7" class="text-center text-muted py-5">
                                        <i class="bi bi-clock-history fs-2 d-block text-secondary mb-2"></i>
                                        No logs found matching your filter criteria.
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
