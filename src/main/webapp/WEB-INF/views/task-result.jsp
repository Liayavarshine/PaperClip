<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="AI Deliverable Result - ${task.title}" />
<c:set var="pageHeading" value="AI Agent Execution Result" />
<c:set var="activePage" value="tasks" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <div class="mb-3 d-flex justify-content-between align-items-center">
            <a href="${pageContext.request.contextPath}/tasks?action=view&id=${task.taskId}" class="text-decoration-none text-muted small">
                &larr; Back to Task Specifications
            </a>
            <span class="badge badge-status status-${task.status.toLowerCase()}">${task.status}</span>
        </div>

        <c:if test="${param.msg == 'execution_success'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-stars me-2"></i> <strong>AI Execution Complete!</strong> Solution generated and queued for human review.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <!-- Result Overview Header Card -->
        <div class="card-surface p-4 mb-4">
            <div class="row align-items-center g-3">
                <div class="col-md-7">
                    <span class="badge bg-primary-subtle text-primary mb-1">Deliverable Output # ${taskResult.resultId}</span>
                    <h4 class="fw-bold mb-1">${task.title}</h4>
                    <div class="d-flex align-items-center text-muted small">
                        <div class="rounded-circle text-white d-flex align-items-center justify-content-center fw-bold me-2" 
                             style="width: 22px; height: 22px; font-size: 0.65rem; background-color: ${agent.avatarColor};">
                            ${agent.name.substring(0,1)}
                        </div>
                        <span>Executed by <strong>${agent.name}</strong> (${agent.role})</span>
                    </div>
                </div>

                <div class="col-md-5">
                    <!-- Telemetry Metrics Box -->
                    <div class="p-3 rounded-2 bg-body-tertiary border d-flex justify-content-around text-center">
                        <div>
                            <small class="text-muted d-block" style="font-size: 0.7rem;">Model</small>
                            <span class="fw-bold text-primary font-monospace small">${taskResult.aiModelUsed}</span>
                        </div>
                        <div class="border-start ps-3">
                            <small class="text-muted d-block" style="font-size: 0.7rem;">Tokens</small>
                            <span class="fw-bold text-body small">${taskResult.tokensUsed}</span>
                        </div>
                        <div class="border-start ps-3">
                            <small class="text-muted d-block" style="font-size: 0.7rem;">Est. Cost</small>
                            <span class="fw-bold text-success small">₹<fmt:formatNumber value="${taskResult.executionCost}" minFractionDigits="4"/></span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <!-- Left: Main Generated Content -->
            <div class="col-lg-8">
                <div class="card-surface p-4 mb-4">
                    <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                        <h5 class="fw-bold m-0"><i class="bi bi-file-earmark-check text-success me-2"></i>Generated Solution</h5>
                        <button class="btn btn-sm btn-outline-secondary" onclick="copyToClipboard('resultOutputBox', this)">
                            <i class="bi bi-clipboard me-1"></i> Copy Content
                        </button>
                    </div>

                    <div id="resultOutputBox" class="render-markdown markdown-result" data-raw="${taskResult.resultContent}">
                        <!-- Rendered by client-side markdown engine -->
                    </div>
                </div>

                <!-- Prompt Inspector (Accordion) -->
                <div class="accordion mb-4" id="promptAccordion">
                    <div class="accordion-item card-surface border">
                        <h2 class="accordion-header" id="headingPrompt">
                            <button class="accordion-button collapsed bg-body-tertiary fw-semibold" type="button" data-bs-toggle="collapse" data-bs-target="#collapsePrompt">
                                <i class="bi bi-code-square me-2 text-primary"></i> View Exact Prompt Sent to AI API
                            </button>
                        </h2>
                        <div id="collapsePrompt" class="accordion-collapse collapse" data-bs-parent="#promptAccordion">
                            <div class="accordion-body">
                                <pre class="bg-body-secondary p-3 rounded text-muted small m-0" style="white-space: pre-wrap; font-family: var(--font-mono);">${taskResult.promptSent}</pre>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Right: Human-in-the-Loop Review Box (Feature 7) -->
            <div class="col-lg-4">
                <div class="card-surface p-4 sticky-top" style="top: 80px;">
                    <div class="d-flex align-items-center mb-3">
                        <i class="bi bi-person-check fs-4 text-warning me-2"></i>
                        <div>
                            <h6 class="fw-bold m-0">Human-in-the-Loop Review</h6>
                            <small class="text-muted">AI output is pending final administrative approval</small>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${not empty taskResult.approvalAction}">
                            <!-- Already Reviewed -->
                            <div class="alert ${taskResult.approvalAction == 'APPROVED' ? 'alert-success' : 'alert-danger'} p-3">
                                <div class="fw-bold mb-1">
                                    <i class="bi ${taskResult.approvalAction == 'APPROVED' ? 'bi-check-circle-fill' : 'bi-x-circle-fill'} me-1"></i>
                                    Decision: ${taskResult.approvalAction}
                                </div>
                                <c:if test="${not empty taskResult.approvalFeedback}">
                                    <div class="small mt-2 pt-2 border-top">
                                        <strong>Feedback:</strong> ${taskResult.approvalFeedback}
                                    </div>
                                </c:if>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <!-- Review Form -->
                            <form action="${pageContext.request.contextPath}/approvals" method="POST">
                                <input type="hidden" name="taskId" value="${task.taskId}">
                                <input type="hidden" name="resultId" value="${taskResult.resultId}">
                                <input type="hidden" name="redirectUrl" value="${pageContext.request.contextPath}/task-result?resultId=${taskResult.resultId}">

                                <div class="mb-3">
                                    <label class="form-label small fw-semibold" for="comments">Reviewer Feedback / Comments</label>
                                    <textarea class="form-control form-control-sm" id="comments" name="comments" rows="3" 
                                              placeholder="Add feedback, architectural critique, or validation notes..."></textarea>
                                </div>

                                <div class="d-grid gap-2">
                                    <button type="submit" name="decision" value="APPROVE" class="btn btn-success fw-semibold shadow-sm">
                                        <i class="bi bi-check2-circle me-1"></i> Approve Deliverable
                                    </button>
                                    <button type="submit" name="decision" value="REJECT" class="btn btn-outline-danger fw-semibold">
                                        <i class="bi bi-x-circle me-1"></i> Reject &amp; Return for Rework
                                    </button>
                                </div>
                            </form>
                        </c:otherwise>
                    </c:choose>

                    <div class="mt-4 pt-3 border-top d-grid gap-2">
                        <a href="${pageContext.request.contextPath}/run-agent?taskId=${task.taskId}" class="btn btn-outline-secondary btn-sm">
                            <i class="bi bi-arrow-repeat me-1"></i> Re-Run Agent on Task
                        </a>
                        <a href="${pageContext.request.contextPath}/approvals" class="btn btn-link text-decoration-none small text-center p-0">
                            View All Pending Approvals &rarr;
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
