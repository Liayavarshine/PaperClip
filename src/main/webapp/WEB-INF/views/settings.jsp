<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="Settings" />
<c:set var="pageHeading" value="Settings" />
<c:set var="activePage" value="settings" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <!-- Toast / Alerts -->
        <c:if test="${param.msg == 'settings_saved'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> Settings and preferences saved successfully!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.msg == 'budgets_reset'}">
            <div class="alert alert-info alert-dismissible fade show" role="alert">
                <i class="bi bi-arrow-counterclockwise me-2"></i> All agent spending counters have been reset to ₹0.00!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="container-fluid" style="max-width: 800px;">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h4 class="fw-bold m-0">Settings</h4>
                    <p class="text-muted small m-0">Manage intelligence engine access, usage rates, and display preferences.</p>
                </div>
            </div>

            <div class="card-surface p-4 shadow-sm mb-4">
                <form action="${pageContext.request.contextPath}/settings" method="POST">
                    <input type="hidden" name="action" value="save_settings">

                    <!-- Section 1: AI Connection -->
                    <div class="mb-4 pb-3 border-bottom">
                        <h6 class="fw-bold mb-2"><i class="bi bi-cpu-fill text-primary me-2"></i>AI Intelligence Connection</h6>
                        <p class="text-muted small mb-3">
                            Connect your AI access keys for enhanced generative capabilities. If left blank, the built-in intelligent engine executes tasks with pre-configured models.
                        </p>

                        <div class="mb-3">
                            <label class="form-label" for="groqApiKey">Primary AI Access Key (Groq / Fast Engine)</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-lightning-charge-fill text-warning"></i></span>
                                <input type="password" class="form-control" id="groqApiKey" name="groqApiKey" 
                                       placeholder="Enter Groq access key (e.g. gsk_...)" value="${settings['GROQ_API_KEY']}">
                                <button class="btn btn-outline-secondary" type="button" onclick="const p = document.getElementById('groqApiKey'); p.type = (p.type === 'password' ? 'text' : 'password');">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                            <small class="text-muted" style="font-size: 0.72rem;">Primary ultra-fast engine powering agent solutions, web pages, and deliverables.</small>
                        </div>

                        <div class="mb-3">
                            <label class="form-label" for="geminiApiKey">Secondary AI Access Key (Google Gemini - Optional)</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-key-fill"></i></span>
                                <input type="password" class="form-control" id="geminiApiKey" name="geminiApiKey" 
                                       placeholder="Enter secondary access key (optional)" value="${settings['GEMINI_API_KEY']}">
                                <button class="btn btn-outline-secondary" type="button" onclick="const p = document.getElementById('geminiApiKey'); p.type = (p.type === 'password' ? 'text' : 'password');">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                            <small class="text-muted" style="font-size: 0.72rem;">Secondary engine used automatically if primary engine is unavailable.</small>
                        </div>
                    </div>

                    <!-- Section 2: Usage & Spending Rates -->
                    <div class="mb-4 pb-3 border-bottom">
                        <h6 class="fw-bold mb-2"><i class="bi bi-calculator text-success me-2"></i>Usage &amp; Spending Rates</h6>
                        <p class="text-muted small mb-3">
                            Define the estimated rate in Indian Rupees (₹) to track agent budgets and trigger threshold protections.
                        </p>

                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label" for="costPer1k">Rate in INR (₹) per 1,000 Compute Units</label>
                                <div class="input-group">
                                    <span class="input-group-text">₹</span>
                                    <input type="number" step="0.01" class="form-control" id="costPer1k" name="costPer1k" 
                                           value="${not empty settings['COST_PER_1K_TOKENS'] ? settings['COST_PER_1K_TOKENS'] : '0.05'}">
                                </div>
                                <small class="text-muted" style="font-size: 0.72rem;">Default: ₹0.05 per 1,000 compute units</small>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label" for="orgName">Organization Name</label>
                                <input type="text" class="form-control" id="orgName" name="orgName" 
                                       value="${settings['ORGANIZATION_NAME']}">
                            </div>
                        </div>
                    </div>

                    <!-- Section 3: Appearance & Preferences -->
                    <div class="mb-4">
                        <h6 class="fw-bold mb-2"><i class="bi bi-palette text-warning me-2"></i>Appearance &amp; Preferences</h6>
                        <p class="text-muted small mb-3">
                            Theme and interface preferences are saved directly to your browser.
                        </p>

                        <div class="col-md-6">
                            <label class="form-label" for="theme">Default Interface Theme</label>
                            <select class="form-select" id="theme" name="theme">
                                <option value="dark" ${currentTheme == 'dark' ? 'selected' : ''}>Dark Mode (Obsidian)</option>
                                <option value="light" ${currentTheme == 'light' ? 'selected' : ''}>Light Mode (Clean Modern)</option>
                            </select>
                        </div>
                    </div>

                    <div class="pt-3 border-top d-flex justify-content-end">
                        <button type="submit" class="btn btn-primary fw-semibold px-4">
                            <i class="bi bi-check-lg me-1"></i> Save Preferences
                        </button>
                    </div>
                </form>
            </div>

            <!-- Spending Reset Card -->
            <div class="card-surface p-4 border-warning shadow-sm">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h6 class="fw-bold text-warning mb-1"><i class="bi bi-arrow-counterclockwise me-2"></i>Reset Spending Counters</h6>
                        <p class="text-muted small mb-0">Reset all agent spending counters back to ₹0.00 for a fresh cycle.</p>
                    </div>
                    <form action="${pageContext.request.contextPath}/settings" method="POST" onsubmit="return confirm('Reset all agent spending meters back to ₹0.00?');">
                        <input type="hidden" name="action" value="reset_all_budgets">
                        <button type="submit" class="btn btn-outline-warning btn-sm fw-semibold">
                            <i class="bi bi-arrow-counterclockwise me-1"></i> Reset All Spending
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
