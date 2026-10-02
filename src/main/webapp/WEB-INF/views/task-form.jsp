<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="${isEdit ? 'Edit Task' : 'Create Task'}" />
<c:set var="pageHeading" value="${isEdit ? 'Update Task Deliverable' : 'Create New Deliverable'}" />
<c:set var="activePage" value="tasks" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <div class="container-fluid" style="max-width: 780px;">
            <div class="mb-3">
                <a href="${pageContext.request.contextPath}/tasks" class="text-decoration-none text-muted small">
                    &larr; Back to Task Board
                </a>
            </div>

            <div class="card-surface p-4 shadow-sm">
                <div class="d-flex justify-content-between align-items-center mb-4 pb-2 border-bottom">
                    <div>
                        <h5 class="fw-bold m-0">${isEdit ? 'Edit Task Specifications' : 'Define New Task &amp; Assign Agent'}</h5>
                        <small class="text-muted">Allocate unit of work to a specialized AI agent persona.</small>
                    </div>
                    <span class="badge bg-primary-subtle text-primary">${isEdit ? 'Modifying Task' : 'New Task'}</span>
                </div>

                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger py-2 small" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i> ${errorMessage}
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/tasks" method="POST">
                    <input type="hidden" name="taskId" value="${task.taskId}">

                    <div class="row g-3">
                        <!-- Project Selection -->
                        <div class="col-12">
                            <label class="form-label" for="projectId">Associated Project Goal *</label>
                            <select class="form-select" id="projectId" name="projectId" required>
                                <option value="">-- Choose Project Goal --</option>
                                <c:forEach var="p" items="${projects}">
                                    <option value="${p.projectId}" ${task.projectId == p.projectId ? 'selected' : ''}>
                                        ${p.name}
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <!-- Task Title -->
                        <div class="col-12">
                            <label class="form-label" for="title">Task Title *</label>
                            <input type="text" class="form-control" id="title" name="title" 
                                   placeholder="e.g. Develop registration module" required value="${task.title}">
                        </div>

                        <!-- Task Description -->
                        <div class="col-12">
                            <label class="form-label" for="description">Task Description &amp; Detailed Instructions *</label>
                            <textarea class="form-control" id="description" name="description" rows="4" required
                                      placeholder="Explain requirements, expected technical outputs, validations, or deliverables in detail...">${task.description}</textarea>
                            <small class="text-muted" style="font-size: 0.72rem;">This prompt will be combined with the agent's persona instruction when executed.</small>
                        </div>

                        <!-- Assigned Agent -->
                        <div class="col-md-6">
                            <label class="form-label" for="assignedAgentId">Assigned AI Agent</label>
                            <select class="form-select" id="assignedAgentId" name="assignedAgentId">
                                <option value="0">-- None (Unassigned) --</option>
                                <c:forEach var="a" items="${agents}">
                                    <option value="${a.agentId}" ${task.assignedAgentId == a.agentId ? 'selected' : ''}>
                                        ${a.name} (${a.role}) - Budget: ₹${a.usedBudget} / ₹${a.monthlyBudget}
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <!-- Priority -->
                        <div class="col-md-3">
                            <label class="form-label" for="priority">Priority</label>
                            <select class="form-select" id="priority" name="priority">
                                <option value="LOW" ${task.priority == 'LOW' ? 'selected' : ''}>LOW</option>
                                <option value="MEDIUM" ${empty task.priority || task.priority == 'MEDIUM' ? 'selected' : ''}>MEDIUM</option>
                                <option value="HIGH" ${task.priority == 'HIGH' ? 'selected' : ''}>HIGH</option>
                                <option value="URGENT" ${task.priority == 'URGENT' ? 'selected' : ''}>URGENT</option>
                            </select>
                        </div>

                        <!-- Status -->
                        <div class="col-md-3">
                            <label class="form-label" for="status">Status</label>
                            <select class="form-select" id="status" name="status">
                                <option value="PENDING" ${task.status == 'PENDING' ? 'selected' : ''}>PENDING</option>
                                <option value="ASSIGNED" ${task.status == 'ASSIGNED' ? 'selected' : ''}>ASSIGNED</option>
                                <option value="IN_PROGRESS" ${task.status == 'IN_PROGRESS' ? 'selected' : ''}>IN_PROGRESS</option>
                                <option value="AWAITING_APPROVAL" ${task.status == 'AWAITING_APPROVAL' ? 'selected' : ''}>AWAITING_APPROVAL</option>
                                <option value="COMPLETED" ${task.status == 'COMPLETED' ? 'selected' : ''}>COMPLETED</option>
                                <option value="REJECTED" ${task.status == 'REJECTED' ? 'selected' : ''}>REJECTED</option>
                            </select>
                        </div>
                    </div>

                    <div class="mt-4 pt-3 border-top d-flex justify-content-end gap-2">
                        <a href="${pageContext.request.contextPath}/tasks" class="btn btn-outline-secondary">Cancel</a>
                        <button type="submit" class="btn btn-primary fw-semibold px-4">
                            <i class="bi bi-check-lg me-1"></i> ${isEdit ? 'Update Task' : 'Save &amp; Assign Task'}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
