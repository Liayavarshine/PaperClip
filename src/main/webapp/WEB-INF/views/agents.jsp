<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="AI Agent Organization" />
<c:set var="pageHeading" value="Virtual AI Organization" />
<c:set var="activePage" value="agents" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <!-- Toast / Alerts -->
        <c:if test="${param.msg == 'saved'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Agent profile saved successfully!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.msg == 'status_updated'}">
            <div class="alert alert-info alert-dismissible fade show" role="alert">
                <i class="bi bi-info-circle-fill me-2"></i> Agent status updated.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.msg == 'budget_reset'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-arrow-counterclockwise me-2"></i> Agent used budget reset to ₹0.00.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.msg == 'agent_deleted'}">
            <div class="alert alert-warning alert-dismissible fade show" role="alert">
                <i class="bi bi-trash-fill me-2"></i> Agent removed from the virtual organization.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <!-- Top Header Action Bar -->
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
            <div>
                <h4 class="fw-bold m-0">AI Workforce &amp; Structure</h4>
                <p class="text-muted small m-0">Manage virtual AI roles, hierarchy, and monthly cost budgets.</p>
            </div>
            <div class="d-flex gap-2">
                <a href="${pageContext.request.contextPath}/agents?action=new" class="btn btn-primary fw-semibold">
                    <i class="bi bi-plus-lg me-1"></i> Add AI Agent
                </a>
            </div>
        </div>

        <!-- Navigation Tabs: Org-Chart vs Card Directory -->
        <ul class="nav nav-pills mb-4" id="agentTabs" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link active fw-semibold" id="hierarchy-tab" data-bs-toggle="pill" data-bs-target="#hierarchy-pane" type="button" role="tab">
                    <i class="bi bi-diagram-3-fill me-1"></i> Org Hierarchy Chart
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link fw-semibold" id="directory-tab" data-bs-toggle="pill" data-bs-target="#directory-pane" type="button" role="tab">
                    <i class="bi bi-grid-fill me-1"></i> Agent Directory (${agents.size()})
                </button>
            </li>
        </ul>

        <div class="tab-content" id="agentTabsContent">
            <!-- TAB 1: Organization Hierarchy Tree -->
            <div class="tab-pane fade show active" id="hierarchy-pane" role="tabpanel">
                <div class="card-surface p-4">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <div>
                            <h6 class="fw-bold m-0"><i class="bi bi-diagram-3 text-primary me-2"></i>Organizational Reporting Structure</h6>
                            <small class="text-muted">Interactive reporting relationships from CEO to Technical Leads and Specialists</small>
                        </div>
                        <span class="badge bg-primary-subtle text-primary">Paperclip Tree Architecture</span>
                    </div>

                    <div class="org-chart-container">
                        <div class="org-tree">
                            <ul>
                                <c:forEach var="root" items="${hierarchy}">
                                    <li>
                                        <!-- Root Node (e.g. CEO) -->
                                        <div class="org-node">
                                            <div class="d-flex align-items-center mb-2">
                                                <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                                                     style="width: 32px; height: 32px; font-size: 0.8rem; background-color: ${root.avatarColor};">
                                                    ${root.name.substring(0,1)}
                                                </div>
                                                <div class="text-start">
                                                    <div class="fw-bold small text-truncate" style="max-width: 140px;">${root.name}</div>
                                                    <span class="badge bg-secondary-subtle text-secondary" style="font-size: 0.65rem;">${root.role}</span>
                                                </div>
                                            </div>
                                            <div class="progress mb-2" style="height: 5px;">
                                                <div class="progress-bar ${root.budgetExceeded ? 'bg-danger' : 'bg-success'}" style="width: ${root.budgetUsagePercentage}%"></div>
                                            </div>
                                            <div class="d-flex justify-content-between text-muted" style="font-size: 0.7rem;">
                                                <span>₹<fmt:formatNumber value="${root.usedBudget}" minFractionDigits="0"/>/₹<fmt:formatNumber value="${root.monthlyBudget}" minFractionDigits="0"/></span>
                                                <span class="badge ${root.status == 'ACTIVE' ? 'bg-success' : 'bg-secondary'}" style="font-size: 0.6rem;">${root.status}</span>
                                            </div>
                                            <div class="mt-2 pt-2 border-top text-center">
                                                <a href="${pageContext.request.contextPath}/agents?action=view&id=${root.agentId}" class="btn btn-sm btn-outline-primary py-0 px-2" style="font-size: 0.72rem;">View Details</a>
                                            </div>
                                        </div>

                                        <!-- Level 2 Reports (e.g. PM) -->
                                        <c:if test="${not empty root.directReports}">
                                            <ul>
                                                <c:forEach var="pm" items="${root.directReports}">
                                                    <li>
                                                        <div class="org-node">
                                                            <div class="d-flex align-items-center mb-2">
                                                                <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                                                                     style="width: 32px; height: 32px; font-size: 0.8rem; background-color: ${pm.avatarColor};">
                                                                    ${pm.name.substring(0,1)}
                                                                </div>
                                                                <div class="text-start">
                                                                    <div class="fw-bold small text-truncate" style="max-width: 140px;">${pm.name}</div>
                                                                    <span class="badge bg-info-subtle text-info" style="font-size: 0.65rem;">${pm.role}</span>
                                                                </div>
                                                            </div>
                                                            <div class="progress mb-2" style="height: 5px;">
                                                                <div class="progress-bar ${pm.budgetExceeded ? 'bg-danger' : 'bg-primary'}" style="width: ${pm.budgetUsagePercentage}%"></div>
                                                            </div>
                                                            <div class="d-flex justify-content-between text-muted" style="font-size: 0.7rem;">
                                                                <span>₹<fmt:formatNumber value="${pm.usedBudget}" minFractionDigits="0"/>/₹<fmt:formatNumber value="${pm.monthlyBudget}" minFractionDigits="0"/></span>
                                                                <span class="badge ${pm.status == 'ACTIVE' ? 'bg-success' : 'bg-secondary'}" style="font-size: 0.6rem;">${pm.status}</span>
                                                            </div>
                                                            <div class="mt-2 pt-2 border-top text-center">
                                                                <a href="${pageContext.request.contextPath}/agents?action=view&id=${pm.agentId}" class="btn btn-sm btn-outline-primary py-0 px-2" style="font-size: 0.72rem;">View Details</a>
                                                            </div>
                                                        </div>

                                                        <!-- Level 3 Reports (Dev, Designer, Tester, Marketing) -->
                                                        <c:if test="${not empty pm.directReports}">
                                                            <ul>
                                                                <c:forEach var="sub" items="${pm.directReports}">
                                                                    <li>
                                                                        <div class="org-node">
                                                                            <div class="d-flex align-items-center mb-2">
                                                                                <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                                                                                     style="width: 32px; height: 32px; font-size: 0.8rem; background-color: ${sub.avatarColor};">
                                                                                    ${sub.name.substring(0,1)}
                                                                                </div>
                                                                                <div class="text-start">
                                                                                    <div class="fw-bold small text-truncate" style="max-width: 140px;">${sub.name}</div>
                                                                                    <span class="badge bg-primary-subtle text-primary" style="font-size: 0.65rem;">${sub.role}</span>
                                                                                </div>
                                                                            </div>
                                                                            <div class="progress mb-2" style="height: 5px;">
                                                                                <div class="progress-bar ${sub.budgetExceeded ? 'bg-danger' : (sub.budgetWarning ? 'bg-warning' : 'bg-success')}" style="width: ${sub.budgetUsagePercentage}%"></div>
                                                                            </div>
                                                                            <div class="d-flex justify-content-between text-muted" style="font-size: 0.7rem;">
                                                                                <span>₹<fmt:formatNumber value="${sub.usedBudget}" minFractionDigits="0"/>/₹<fmt:formatNumber value="${sub.monthlyBudget}" minFractionDigits="0"/></span>
                                                                                <span class="badge ${sub.status == 'ACTIVE' ? 'bg-success' : 'bg-secondary'}" style="font-size: 0.6rem;">${sub.status}</span>
                                                                            </div>
                                                                            <div class="mt-2 pt-2 border-top text-center">
                                                                                <a href="${pageContext.request.contextPath}/agents?action=view&id=${sub.agentId}" class="btn btn-sm btn-outline-primary py-0 px-2" style="font-size: 0.72rem;">View Details</a>
                                                                            </div>
                                                                        </div>
                                                                    </li>
                                                                </c:forEach>
                                                            </ul>
                                                        </c:if>
                                                    </li>
                                                </c:forEach>
                                            </ul>
                                        </c:if>
                                    </li>
                                </c:forEach>
                            </ul>
                        </div>
                    </div>
                </div>
            </div>

            <!-- TAB 2: Agent Directory Cards & Controls -->
            <div class="tab-pane fade" id="directory-pane" role="tabpanel">
                <div class="row g-4">
                    <c:forEach var="agent" items="${agents}">
                        <div class="col-md-6 col-lg-4">
                            <div class="card-surface p-4 h-100 d-flex flex-direction-column justify-content-between">
                                <div>
                                    <!-- Top row: Avatar & Status -->
                                    <div class="d-flex justify-content-between align-items-start mb-3">
                                        <div class="d-flex align-items-center">
                                            <div class="rounded-3 text-white d-flex align-items-center justify-content-center fw-bold me-3 shadow-sm" 
                                                 style="width: 44px; height: 44px; font-size: 1.25rem; background-color: ${agent.avatarColor};">
                                                ${agent.name.substring(0,1)}
                                            </div>
                                            <div>
                                                <h6 class="fw-bold m-0">
                                                    <a href="${pageContext.request.contextPath}/agents?action=view&id=${agent.agentId}" class="text-decoration-none">
                                                        ${agent.name}
                                                    </a>
                                                </h6>
                                                <span class="badge bg-secondary-subtle text-secondary small">${agent.role}</span>
                                            </div>
                                        </div>
                                        <span class="badge ${agent.status == 'ACTIVE' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'} rounded-pill">
                                            ${agent.status}
                                        </span>
                                    </div>

                                    <p class="text-muted small mb-3" style="min-height: 40px;">
                                        ${agent.description}
                                    </p>

                                    <!-- Telemetry & Specs -->
                                    <div class="p-2 mb-3 rounded-2 bg-body-tertiary small">
                                        <div class="d-flex justify-content-between text-muted mb-1">
                                            <span>Provider / Model:</span>
                                            <span class="fw-semibold text-primary">${agent.aiModel}</span>
                                        </div>
                                        <div class="d-flex justify-content-between text-muted mb-1">
                                            <span>Reporting To:</span>
                                            <span>${not empty agent.parentAgentName ? agent.parentAgentName : 'Root (Board)'}</span>
                                        </div>
                                        <div class="d-flex justify-content-between text-muted">
                                            <span>Assigned Tasks:</span>
                                            <span class="badge bg-primary rounded-pill">${agent.assignedTasksCount}</span>
                                        </div>
                                    </div>

                                    <!-- Budget Meter (Feature 8) -->
                                    <div class="mb-3">
                                        <div class="d-flex justify-content-between text-muted small mb-1">
                                            <span>Budget Consumption</span>
                                            <span class="fw-semibold">
                                                ₹<fmt:formatNumber value="${agent.usedBudget}" minFractionDigits="2"/> / ₹<fmt:formatNumber value="${agent.monthlyBudget}" minFractionDigits="0"/>
                                            </span>
                                        </div>
                                        <div class="progress" style="height: 7px;">
                                            <div class="progress-bar ${agent.budgetExceeded ? 'bg-danger' : (agent.budgetWarning ? 'bg-warning' : 'bg-success')}" 
                                                 role="progressbar" style="width: ${agent.budgetUsagePercentage}%"></div>
                                        </div>
                                        <c:if test="${agent.budgetExceeded}">
                                            <div class="text-danger small mt-1 fw-semibold">
                                                <i class="bi bi-exclamation-octagon-fill"></i> Budget Limit Reached (AI Blocked)
                                            </div>
                                        </c:if>
                                    </div>
                                </div>

                                <!-- Action Buttons -->
                                <div class="pt-3 border-top d-flex justify-content-between align-items-center">
                                    <div class="btn-group">
                                        <a href="${pageContext.request.contextPath}/agents?action=view&id=${agent.agentId}" class="btn btn-sm btn-outline-secondary" title="View details">
                                            <i class="bi bi-eye"></i>
                                        </a>
                                        <a href="${pageContext.request.contextPath}/agents?action=edit&id=${agent.agentId}" class="btn btn-sm btn-outline-secondary" title="Edit agent">
                                            <i class="bi bi-pencil"></i>
                                        </a>
                                        <a href="${pageContext.request.contextPath}/agents?action=toggle&id=${agent.agentId}" class="btn btn-sm btn-outline-secondary" title="Toggle active status">
                                            <i class="bi ${agent.status == 'ACTIVE' ? 'bi-pause-circle text-warning' : 'bi-play-circle text-success'}"></i>
                                        </a>
                                        <a href="${pageContext.request.contextPath}/agents?action=reset-budget&id=${agent.agentId}" class="btn btn-sm btn-outline-secondary" title="Reset Budget" onclick="return confirm('Reset used budget back to ₹0.00 for this agent?');">
                                            <i class="bi bi-arrow-counterclockwise text-info"></i>
                                        </a>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/agents?action=delete&id=${agent.agentId}" class="btn btn-sm btn-outline-danger" title="Delete agent" onclick="return confirm('Delete agent ${agent.name}?');">
                                        <i class="bi bi-trash"></i>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
