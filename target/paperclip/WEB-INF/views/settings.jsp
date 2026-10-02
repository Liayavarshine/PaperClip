<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="pageTitle" value="System Settings &amp; AI Config" />
<c:set var="pageHeading" value="System Configuration &amp; AI Integration" />
<c:set var="activePage" value="settings" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <!-- Toast / Alerts -->
        <c:if test="${param.msg == 'settings_saved'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> System settings and preferences saved!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${param.msg == 'budgets_reset'}">
            <div class="alert alert-info alert-dismissible fade show" role="alert">
                <i class="bi bi-arrow-counterclockwise me-2"></i> All agent budgets have been reset to ₹0.00 for a fresh demonstration!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="container-fluid" style="max-width: 800px;">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h4 class="fw-bold m-0">Settings &amp; Integration</h4>
                    <p class="text-muted small m-0">Manage Google Gemini API credentials, token costing, and UI preferences.</p>
                </div>
            </div>

            <div class="card-surface p-4 shadow-sm mb-4">
                <form action="${pageContext.request.contextPath}/settings" method="POST">
                    <input type="hidden" name="action" value="save_settings">

                    <!-- Section 1: AI API Configuration -->
                    <div class="mb-4 pb-3 border-bottom">
                        <h6 class="fw-bold mb-2"><i class="bi bi-cpu-fill text-primary me-2"></i>AI Provider Integration (Google Gemini)</h6>
                        <p class="text-muted small mb-3">
                            Connect your Google Gemini API key for real-time generative execution. If left blank, the built-in resilient role-based AI simulator will execute automatically for offline evaluation and viva demos.
                        </p>

                        <div class="mb-3">
                            <label class="form-label" for="geminiApiKey">Google Gemini API Key</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-key-fill"></i></span>
                                <input type="password" class="form-control" id="geminiApiKey" name="geminiApiKey" 
                                       placeholder="AIzaSy..." value="${settings['GEMINI_API_KEY']}">
                                <button class="btn btn-outline-secondary" type="button" onclick="const p = document.getElementById('geminiApiKey'); p.type = (p.type === 'password' ? 'text' : 'password');">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                            <small class="text-muted" style="font-size: 0.72rem;">Stored securely in the MySQL <code>system_settings</code> table.</small>
                        </div>
                    </div>

                    <!-- Section 2: Token Billing & Telemetry -->
                    <div class="mb-4 pb-3 border-bottom">
                        <h6 class="fw-bold mb-2"><i class="bi bi-calculator text-success me-2"></i>Cost Monitoring Formula (Feature 8)</h6>
                        <p class="text-muted small mb-3">
                            Define the estimated token cost rate in Indian Rupees (₹) to track agent budgets and trigger threshold protections.
                        </p>

                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label" for="costPer1k">Cost in INR (₹) per 1,000 Tokens</label>
                                <div class="input-group">
                                    <span class="input-group-text">₹</span>
                                    <input type="number" step="0.01" class="form-control" id="costPer1k" name="costPer1k" 
                                           value="${not empty settings['COST_PER_1K_TOKENS'] ? settings['COST_PER_1K_TOKENS'] : '0.05'}">
                                </div>
                                <small class="text-muted" style="font-size: 0.72rem;">Default: ₹0.05 per 1,000 tokens</small>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label" for="orgName">Virtual Organization Name</label>
                                <input type="text" class="form-control" id="orgName" name="orgName" 
                                       value="${settings['ORGANIZATION_NAME']}">
                            </div>
                        </div>
                    </div>

                    <!-- Section 3: UI Cookies & Theme Preferences (Feature 10) -->
                    <div class="mb-4">
                        <h6 class="fw-bold mb-2"><i class="bi bi-cookie text-warning me-2"></i>User Preferences &amp; Cookies</h6>
                        <p class="text-muted small mb-3">
                            Theme preferences and "Remember Me" credentials are maintained via browser cookies (never storing passwords).
                        </p>

                        <div class="col-md-6">
                            <label class="form-label" for="theme">Default Interface Theme (Cookie)</label>
                            <select class="form-select" id="theme" name="theme">
                                <option value="dark" ${currentTheme == 'dark' ? 'selected' : ''}>Dark Mode (Paperclip Obsidian)</option>
                                <option value="light" ${currentTheme == 'light' ? 'selected' : ''}>Light Mode (Clean Modern)</option>
                            </select>
                        </div>
                    </div>

                    <div class="pt-3 border-top d-flex justify-content-end">
                        <button type="submit" class="btn btn-primary fw-semibold px-4">
                            <i class="bi bi-check-lg me-1"></i> Save Configuration
                        </button>
                    </div>
                </form>
            </div>

            <!-- College Demonstration Helper Card -->
            <div class="card-surface p-4 border-warning shadow-sm">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <h6 class="fw-bold text-warning mb-1"><i class="bi bi-mortarboard-fill me-2"></i>College Viva / Demo Utility</h6>
                        <p class="text-muted small mb-0">Reset all agent budget consumption meters back to ₹0.00 for a fresh demonstration scenario.</p>
                    </div>
                    <form action="${pageContext.request.contextPath}/settings" method="POST" onsubmit="return confirm('Reset all agent budgets back to ₹0.00?');">
                        <input type="hidden" name="action" value="reset_all_budgets">
                        <button type="submit" class="btn btn-outline-warning btn-sm fw-semibold">
                            <i class="bi bi-arrow-counterclockwise me-1"></i> Reset All Budgets
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </main>
<jsp:include page="common/footer.jsp" />
