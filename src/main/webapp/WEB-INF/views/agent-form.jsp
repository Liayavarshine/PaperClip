<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="${isEdit ? 'Edit AI Agent' : 'Create AI Agent'}" />
<c:set var="pageHeading" value="${isEdit ? 'Configure Agent Persona' : 'Onboard New AI Agent'}" />
<c:set var="activePage" value="agents" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <div class="container-fluid" style="max-width: 800px;">
            <div class="mb-3">
                <a href="${pageContext.request.contextPath}/agents" class="text-decoration-none text-muted small">
                    &larr; Back to AI Workforce
                </a>
            </div>

            <div class="card-surface p-4 shadow-sm">
                <div class="d-flex justify-content-between align-items-center mb-4 pb-2 border-bottom">
                    <div>
                        <h5 class="fw-bold m-0">${isEdit ? 'Edit Agent Configuration' : 'Create Virtual AI Agent'}</h5>
                        <small class="text-muted">Define persona, hierarchy reporting line, and monthly spending budget.</small>
                    </div>
                    <span class="badge bg-primary-subtle text-primary">${isEdit ? 'Modifying Persona' : 'New Agent'}</span>
                </div>

                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger py-2 small" role="alert">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i> ${errorMessage}
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/agents" method="POST">
                    <input type="hidden" name="agentId" value="${agent.agentId}">

                    <div class="row g-3">
                        <!-- Agent Name -->
                        <div class="col-md-7">
                            <label class="form-label" for="name">Agent Name *</label>
                            <input type="text" class="form-control" id="name" name="name" 
                                   placeholder="e.g. Devon Code (Dev)" required value="${agent.name}">
                        </div>

                        <!-- Role -->
                        <div class="col-md-5">
                            <label class="form-label" for="role">Organizational Role *</label>
                            <select class="form-select" id="role" name="role" required>
                                <option value="Project Manager" ${agent.role == 'Project Manager' ? 'selected' : ''}>Project Manager</option>
                                <option value="Developer Agent" ${agent.role == 'Developer Agent' ? 'selected' : ''}>Developer Agent</option>
                                <option value="Designer Agent" ${agent.role == 'Designer Agent' ? 'selected' : ''}>Designer Agent</option>
                                <option value="Tester Agent" ${agent.role == 'Tester Agent' ? 'selected' : ''}>Tester Agent</option>
                                <option value="Marketing Agent" ${agent.role == 'Marketing Agent' ? 'selected' : ''}>Marketing Agent</option>
                                <option value="CEO Agent" ${agent.role == 'CEO Agent' ? 'selected' : ''}>CEO Agent</option>
                            </select>
                        </div>

                        <!-- Description -->
                        <div class="col-12">
                            <label class="form-label" for="description">Role Description &amp; Responsibilities</label>
                            <textarea class="form-control" id="description" name="description" rows="2" 
                                      placeholder="Brief summary of agent expertise and capabilities">${agent.description}</textarea>
                        </div>

                        <!-- AI Provider & Model -->
                        <div class="col-md-6">
                            <label class="form-label" for="aiProvider">Intelligence Engine</label>
                            <select class="form-select" id="aiProvider" name="aiProvider">
                                <option value="Google Gemini" ${agent.aiProvider == 'Google Gemini' ? 'selected' : ''}>Google Gemini (Recommended)</option>
                                <option value="Anthropic Claude" ${agent.aiProvider == 'Anthropic Claude' ? 'selected' : ''}>Anthropic Claude</option>
                                <option value="OpenAI" ${agent.aiProvider == 'OpenAI' ? 'selected' : ''}>OpenAI</option>
                                <option value="Local LLM" ${agent.aiProvider == 'Local LLM' ? 'selected' : ''}>Local LLM</option>
                            </select>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label" for="aiModel">Capability Tier</label>
                            <input type="text" class="form-control" id="aiModel" name="aiModel" 
                                   placeholder="gemini-1.5-flash" value="${agent.aiModel}">
                        </div>

                        <!-- Parent Agent (Hierarchy) -->
                        <div class="col-md-6">
                            <label class="form-label" for="parentAgentId">Reports To (Parent Agent)</label>
                            <select class="form-select" id="parentAgentId" name="parentAgentId">
                                <option value="0">-- None (Root Executive / Board) --</option>
                                <c:forEach var="p" items="${potentialParents}">
                                    <c:if test="${p.agentId != agent.agentId}">
                                        <option value="${p.agentId}" ${agent.parentAgentId == p.agentId ? 'selected' : ''}>
                                            ${p.name} (${p.role})
                                        </option>
                                    </c:if>
                                </c:forEach>
                            </select>
                            <small class="text-muted" style="font-size: 0.72rem;">Defines hierarchy connection in Org Chart.</small>
                        </div>

                        <!-- Monthly Budget -->
                        <div class="col-md-6">
                            <label class="form-label" for="monthlyBudget">Monthly Cost Budget (₹) *</label>
                            <div class="input-group">
                                <span class="input-group-text">₹</span>
                                <input type="number" step="1" class="form-control" id="monthlyBudget" name="monthlyBudget" 
                                       placeholder="100.00" required value="${agent.monthlyBudget}">
                            </div>
                            <small class="text-muted" style="font-size: 0.72rem;">AI runs will be automatically halted when budget is reached.</small>
                        </div>

                        <!-- Status & Avatar Color -->
                        <div class="col-md-6">
                            <label class="form-label" for="status">Operational Status</label>
                            <select class="form-select" id="status" name="status">
                                <option value="ACTIVE" ${agent.status == 'ACTIVE' ? 'selected' : ''}>ACTIVE (Available for execution)</option>
                                <option value="INACTIVE" ${agent.status == 'INACTIVE' ? 'selected' : ''}>INACTIVE (Paused)</option>
                            </select>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label" for="avatarColor">Badge Accent Color</label>
                            <input type="color" class="form-control form-control-color w-100" id="avatarColor" name="avatarColor" 
                                   value="${not empty agent.avatarColor ? agent.avatarColor : '#4f46e5'}" title="Choose agent badge color">
                        </div>

                        <!-- System Prompt / Persona Instructions -->
                        <div class="col-12">
                            <label class="form-label" for="systemPrompt">Working Style &amp; Instructions</label>
                            <textarea class="form-control" id="systemPrompt" name="systemPrompt" rows="3" 
                                      placeholder="You are an expert specialist... Focus on high quality, thorough planning, and user experience.">${agent.systemPrompt}</textarea>
                            <small class="text-muted" style="font-size: 0.72rem;">These instructions guide how the agent approaches and completes every assigned task.</small>
                        </div>
                    </div>

                    <div class="mt-4 pt-3 border-top d-flex justify-content-end gap-2">
                        <a href="${pageContext.request.contextPath}/agents" class="btn btn-outline-secondary">Cancel</a>
                        <button type="submit" class="btn btn-primary fw-semibold px-4">
                            <i class="bi bi-check-lg me-1"></i> ${isEdit ? 'Update Agent' : 'Create Agent'}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
