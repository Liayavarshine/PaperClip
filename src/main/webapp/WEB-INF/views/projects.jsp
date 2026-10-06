<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="Projects &amp; Goals" />
<c:set var="pageHeading" value="Organizational Goals &amp; Projects" />
<c:set var="activePage" value="projects" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <!-- Toast / Alerts -->
        <c:if test="${param.msg == 'saved'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Project initiative saved successfully!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.msg == 'project_deleted'}">
            <div class="alert alert-warning alert-dismissible fade show" role="alert">
                <i class="bi bi-trash-fill me-2"></i> Project and its associated tasks deleted.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
            <div>
                <h4 class="fw-bold m-0">Strategic Initiatives &amp; Projects</h4>
                <p class="text-muted small m-0">Create personal projects or view organizational initiatives.</p>
            </div>
            <div class="d-flex align-items-center gap-2">
                <div class="btn-group p-1 bg-body-tertiary rounded-pill border border-subtle" role="group">
                    <a href="${pageContext.request.contextPath}/projects?scope=my" 
                       class="btn btn-sm rounded-pill px-3 ${currentScope == 'my' ? 'btn-primary fw-semibold' : 'btn-outline-secondary border-0'}">
                        <i class="bi bi-person-fill me-1"></i> My Projects
                    </a>
                    <a href="${pageContext.request.contextPath}/projects?scope=all" 
                       class="btn btn-sm rounded-pill px-3 ${currentScope != 'my' ? 'btn-primary fw-semibold' : 'btn-outline-secondary border-0'}">
                        <i class="bi bi-people-fill me-1"></i> All Projects
                    </a>
                </div>
                <a href="${pageContext.request.contextPath}/projects?action=new" class="btn btn-primary rounded-pill px-3 fw-semibold">
                    <i class="bi bi-plus-lg me-1"></i> New Project / Goal
                </a>
            </div>
        </div>

        <div class="row g-4">
            <c:if test="${empty projects}">
                <div class="col-12 text-center py-5">
                    <div class="card-surface p-5 text-center mx-auto" style="max-width: 550px;">
                        <i class="bi bi-briefcase text-primary fs-1 mb-3 d-block"></i>
                        <h5 class="fw-bold mb-2">No Projects Found</h5>
                        <p class="text-muted small mb-4">Click below to create your initiative and orchestrate AI agents.</p>
                        <a href="${pageContext.request.contextPath}/projects?action=new" class="btn btn-primary fw-semibold">
                            <i class="bi bi-plus-lg me-1"></i> Create Project
                        </a>
                    </div>
                </div>
            </c:if>
            <c:forEach var="proj" items="${projects}">
                <div class="col-lg-6">
                    <div class="card-surface p-4 h-100 d-flex flex-column justify-content-between">
                        <div>
                            <div class="d-flex justify-content-between align-items-start mb-2">
                                <div class="d-flex align-items-center gap-2">
                                    <span class="badge bg-primary-subtle text-primary">${proj.status}</span>
                                    <c:choose>
                                        <c:when test="${not empty proj.userId and proj.userId == sessionScope.userId}">
                                            <span class="badge bg-success-subtle text-success border border-success-subtle">
                                                <i class="bi bi-person-check-fill me-1"></i>Created by You
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle">
                                                <i class="bi bi-person me-1"></i>Owner: ${not empty proj.ownerName ? proj.ownerName : 'System'}
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="dropdown">
                                    <button class="btn btn-sm btn-link text-muted p-0" type="button" data-bs-toggle="dropdown">
                                        <i class="bi bi-three-dots-vertical"></i>
                                    </button>
                                    <ul class="dropdown-menu dropdown-menu-end shadow">
                                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/projects?action=view&id=${proj.projectId}"><i class="bi bi-eye me-2"></i>View Project</a></li>
                                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/projects?action=edit&id=${proj.projectId}"><i class="bi bi-pencil me-2"></i>Edit Details</a></li>
                                        <li><a class="dropdown-item" href="${pageContext.request.contextPath}/tasks?action=new&projectId=${proj.projectId}"><i class="bi bi-plus-circle me-2"></i>Add Task</a></li>
                                        <li><hr class="dropdown-divider"></li>
                                        <li><a class="dropdown-item text-danger" href="${pageContext.request.contextPath}/projects?action=delete&id=${proj.projectId}" onclick="return confirm('Delete this project? All associated tasks will be removed.');"><i class="bi bi-trash me-2"></i>Delete</a></li>
                                    </ul>
                                </div>
                            </div>

                            <h5 class="fw-bold mb-2">
                                <a href="${pageContext.request.contextPath}/projects?action=view&id=${proj.projectId}" class="text-decoration-none">
                                    ${proj.name}
                                </a>
                            </h5>

                            <!-- Target Goal Callout -->
                            <div class="p-3 mb-3 rounded-2 bg-body-tertiary border-start border-4 border-primary">
                                <div class="text-primary small fw-bold text-uppercase mb-1">
                                    <i class="bi bi-flag-fill me-1"></i> Objective / Goal Definition
                                </div>
                                <p class="small text-body mb-0">${proj.goal}</p>
                            </div>

                            <p class="text-muted small mb-3">${proj.description}</p>
                        </div>

                        <div>
                            <!-- Progress Bar -->
                            <div class="d-flex justify-content-between align-items-center text-muted small mb-1" style="font-size: 0.8rem;">
                                <span>Completion Progress</span>
                                <span class="fw-bold text-primary">${proj.progressPercentage}% (${proj.completedTasks}/${proj.totalTasks} approved)</span>
                            </div>
                            <div class="progress mb-3" style="height: 8px;">
                                <div class="progress-bar bg-primary" role="progressbar" style="width: ${proj.progressPercentage}%"></div>
                            </div>

                            <!-- Meta details & Actions -->
                            <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                <div class="small text-muted">
                                    <i class="bi bi-calendar3 me-1"></i> Target: <fmt:formatDate value="${proj.targetDate}" pattern="MMM dd, yyyy" />
                                </div>
                                <div class="d-flex gap-2">
                                    <a href="${pageContext.request.contextPath}/tasks?projectId=${proj.projectId}" class="btn btn-sm btn-outline-secondary">
                                        Tasks (${proj.totalTasks})
                                    </a>
                                    <a href="${pageContext.request.contextPath}/projects?action=view&id=${proj.projectId}" class="btn btn-sm btn-primary">
                                        View Goal Details &rarr;
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
