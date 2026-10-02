<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="${isEdit ? 'Edit Project' : 'Define Strategic Goal'}" />
<c:set var="pageHeading" value="${isEdit ? 'Update Project Initiative' : 'Define New Goal / Project'}" />
<c:set var="activePage" value="projects" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <div class="container-fluid" style="max-width: 780px;">
            <div class="mb-3">
                <a href="${pageContext.request.contextPath}/projects" class="text-decoration-none text-muted small">
                    &larr; Back to Projects &amp; Goals
                </a>
            </div>

            <div class="card-surface p-4 shadow-sm">
                <div class="d-flex justify-content-between align-items-center mb-4 pb-2 border-bottom">
                    <div>
                        <h5 class="fw-bold m-0">${isEdit ? 'Edit Project Specifications' : 'Define New Organizational Goal'}</h5>
                        <small class="text-muted">Set target deliverables, deadlines, and orchestrate agent tasks.</small>
                    </div>
                    <span class="badge bg-primary-subtle text-primary">${isEdit ? 'Editing Goal' : 'New Goal'}</span>
                </div>

                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger py-2 small" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i> ${errorMessage}
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/projects" method="POST">
                    <input type="hidden" name="projectId" value="${project.projectId}">

                    <div class="row g-3">
                        <div class="col-12">
                            <label class="form-label" for="name">Project / Initiative Name *</label>
                            <input type="text" class="form-control" id="name" name="name" 
                                   placeholder="e.g. Online College Event Registration System" required value="${project.name}">
                        </div>

                        <div class="col-12">
                            <label class="form-label" for="goal">Objective / Defined Goal Statement *</label>
                            <textarea class="form-control" id="goal" name="goal" rows="3" required
                                      placeholder="e.g. Build an Online College Event Registration System with event catalog, online student registration, payment processing, and admin reporting.">${project.goal}</textarea>
                            <small class="text-muted" style="font-size: 0.72rem;">This goal statement will be fed into the context of every AI agent executing tasks under this project.</small>
                        </div>

                        <div class="col-12">
                            <label class="form-label" for="description">Detailed Description &amp; Background</label>
                            <textarea class="form-control" id="description" name="description" rows="2" 
                                      placeholder="Provide technical or business background for the AI workforce">${project.description}</textarea>
                        </div>

                        <div class="col-md-4">
                            <label class="form-label" for="status">Project Status</label>
                            <select class="form-select" id="status" name="status">
                                <option value="PLANNING" ${project.status == 'PLANNING' ? 'selected' : ''}>PLANNING</option>
                                <option value="IN_PROGRESS" ${project.status == 'IN_PROGRESS' ? 'selected' : ''}>IN_PROGRESS</option>
                                <option value="COMPLETED" ${project.status == 'COMPLETED' ? 'selected' : ''}>COMPLETED</option>
                                <option value="ON_HOLD" ${project.status == 'ON_HOLD' ? 'selected' : ''}>ON_HOLD</option>
                            </select>
                        </div>

                        <div class="col-md-4">
                            <label class="form-label" for="startDate">Start Date</label>
                            <input type="date" class="form-control" id="startDate" name="startDate" value="${project.startDate}">
                        </div>

                        <div class="col-md-4">
                            <label class="form-label" for="targetDate">Target Completion Date</label>
                            <input type="date" class="form-control" id="targetDate" name="targetDate" value="${project.targetDate}">
                        </div>
                    </div>

                    <div class="mt-4 pt-3 border-top d-flex justify-content-end gap-2">
                        <a href="${pageContext.request.contextPath}/projects" class="btn btn-outline-secondary">Cancel</a>
                        <button type="submit" class="btn btn-primary fw-semibold px-4">
                            <i class="bi bi-check-lg me-1"></i> ${isEdit ? 'Save Changes' : 'Create Goal'}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
