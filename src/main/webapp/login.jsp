<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="${not empty currentTheme ? currentTheme : 'dark'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In &amp; Register | Paperclip AI Agent Orchestrator</title>
    
    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;500;600&display=swap" rel="stylesheet">

    <!-- Bootstrap 5.3 CSS & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="d-flex align-items-center justify-content-center min-vh-100 py-4">

<div class="container" style="max-width: 480px;">
    <!-- Logo & Title -->
    <div class="text-center mb-4">
        <div class="brand-icon-box mx-auto mb-3" style="width: 54px; height: 54px; font-size: 1.75rem;">
            <i class="bi bi-cpu-fill"></i>
        </div>
        <h3 class="fw-bold m-0">PaperClip AI</h3>
        <p class="text-muted small mt-1">Virtual Agent Organization &amp; Task Orchestration</p>
    </div>

    <!-- Main Card -->
    <div class="card-surface p-4 shadow-lg border">
        <!-- Tab Selector: Sign In vs Create Account -->
        <ul class="nav nav-pills nav-fill mb-4 p-1 rounded-3 bg-body-tertiary" id="authTabs" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link ${activeTab == 'register' || param.tab == 'register' ? '' : 'active'} py-2 fw-semibold small" 
                        id="loginTabBtn" data-bs-toggle="pill" data-bs-target="#loginPane" type="button" role="tab">
                    <i class="bi bi-box-arrow-in-right me-1"></i> Sign In
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link ${activeTab == 'register' || param.tab == 'register' ? 'active' : ''} py-2 fw-semibold small" 
                        id="registerTabBtn" data-bs-toggle="pill" data-bs-target="#registerPane" type="button" role="tab">
                    <i class="bi bi-person-plus-fill me-1"></i> Create Account
                </button>
            </li>
        </ul>

        <!-- Notifications -->
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger py-2 small d-flex align-items-center mb-3" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2 fs-6"></i>
                <div>${errorMessage}</div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'auth_required'}">
            <div class="alert alert-warning py-2 small d-flex align-items-center mb-3" role="alert">
                <i class="bi bi-shield-lock-fill me-2 fs-6"></i>
                <div>Please sign in to access protected orchestration features.</div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'logged_out'}">
            <div class="alert alert-info py-2 small d-flex align-items-center mb-3" role="alert">
                <i class="bi bi-info-circle-fill me-2 fs-6"></i>
                <div>You have been logged out securely.</div>
            </div>
        </c:if>

        <div class="tab-content" id="authTabsContent">
            <!-- TAB 1: Existing Account Sign In -->
            <div class="tab-pane fade ${activeTab == 'register' || param.tab == 'register' ? '' : 'show active'}" id="loginPane" role="tabpanel">
                <form action="${pageContext.request.contextPath}/login" method="POST">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold" for="username">Username</label>
                        <div class="input-group">
                            <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-person"></i></span>
                            <input type="text" class="form-control border-start-0" id="username" name="username" 
                                   placeholder="Enter username" required autofocus 
                                   value="${not empty rememberedUsername ? rememberedUsername : 'admin'}">
                        </div>
                    </div>

                    <div class="mb-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <label class="form-label small fw-semibold" for="password">Password</label>
                            <small class="text-muted" style="font-size: 0.72rem;">Admin: admin123</small>
                        </div>
                        <div class="input-group">
                            <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-key"></i></span>
                            <input type="password" class="form-control border-start-0" id="password" name="password" 
                                   placeholder="Enter password" required value="admin123">
                            <button class="btn btn-outline-secondary" type="button" onclick="togglePass('password', this)">
                                <i class="bi bi-eye"></i>
                            </button>
                        </div>
                    </div>

                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox" id="rememberMe" name="rememberMe" 
                                   ${not empty isRemembered and isRemembered ? 'checked' : 'checked'}>
                            <label class="form-check-label small" for="rememberMe">
                                Remember username
                            </label>
                        </div>
                        <a href="${pageContext.request.contextPath}/settings?action=toggle-theme" class="text-decoration-none small text-muted">
                            <i class="bi bi-circle-half me-1"></i> Toggle Theme
                        </a>
                    </div>

                    <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold shadow-sm">
                        <i class="bi bi-box-arrow-in-right me-1"></i> Sign In to Workspace &rarr;
                    </button>
                </form>

                <div class="mt-4 pt-3 border-top text-center text-muted small">
                    <p class="mb-1 text-muted" style="font-size: 0.78rem;">Don't have an account yet?</p>
                    <button type="button" class="btn btn-sm btn-outline-primary px-3" onclick="switchToTab('registerTabBtn')">
                        <i class="bi bi-person-plus me-1"></i> Register New Account
                    </button>
                </div>
            </div>

            <!-- TAB 2: New Account Registration -->
            <div class="tab-pane fade ${activeTab == 'register' || param.tab == 'register' ? 'show active' : ''}" id="registerPane" role="tabpanel">
                <form action="${pageContext.request.contextPath}/register" method="POST" onsubmit="return validateRegister(this)">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold" for="regFullName">Full Name *</label>
                        <div class="input-group">
                            <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-card-heading"></i></span>
                            <input type="text" class="form-control border-start-0" id="regFullName" name="fullName" 
                                   placeholder="e.g. Liayavarshine R" required value="${regFullName}">
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label small fw-semibold" for="regUsername">Username *</label>
                        <div class="input-group">
                            <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-person-at"></i></span>
                            <input type="text" class="form-control border-start-0" id="regUsername" name="username" 
                                   placeholder="e.g. liaya" required pattern="[a-zA-Z0-9_.-]{3,30}"
                                   title="3-30 letters, numbers, hyphens, or underscores" value="${regUsername}">
                        </div>
                        <small class="text-muted" style="font-size: 0.7rem;">Used to log into your account.</small>
                    </div>

                    <div class="mb-3">
                        <label class="form-label small fw-semibold" for="regEmail">Email Address *</label>
                        <div class="input-group">
                            <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-envelope"></i></span>
                            <input type="email" class="form-control border-start-0" id="regEmail" name="email" 
                                   placeholder="e.g. liaya@example.com" required value="${regEmail}">
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label small fw-semibold" for="regPassword">Password *</label>
                        <div class="input-group">
                            <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-shield-lock"></i></span>
                            <input type="password" class="form-control border-start-0" id="regPassword" name="password" 
                                   placeholder="At least 6 characters" required minlength="6">
                            <button class="btn btn-outline-secondary" type="button" onclick="togglePass('regPassword', this)">
                                <i class="bi bi-eye"></i>
                            </button>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label class="form-label small fw-semibold" for="regConfirmPassword">Confirm Password *</label>
                        <div class="input-group">
                            <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-check-all"></i></span>
                            <input type="password" class="form-control border-start-0" id="regConfirmPassword" name="confirmPassword" 
                                   placeholder="Re-enter password" required minlength="6">
                        </div>
                    </div>

                    <button type="submit" class="btn btn-success w-100 py-2 fw-semibold shadow-sm">
                        <i class="bi bi-check-circle me-1"></i> Create My Account &rarr;
                    </button>
                </form>

                <div class="mt-4 pt-3 border-top text-center text-muted small">
                    <p class="mb-1 text-muted" style="font-size: 0.78rem;">Already have an existing account?</p>
                    <button type="button" class="btn btn-sm btn-outline-secondary px-3" onclick="switchToTab('loginTabBtn')">
                        <i class="bi bi-box-arrow-in-right me-1"></i> Sign In to Existing Account
                    </button>
                </div>
            </div>
        </div>

        <div class="mt-4 pt-3 border-top text-center text-muted small">
            <div><i class="bi bi-person-badge-fill me-1 text-primary"></i> <strong>Built-in Administrator Access</strong></div>
            <div class="mt-1" style="font-size: 0.74rem;">Demo Credentials: <code>admin</code> / <code>admin123</code></div>
        </div>
    </div>

    <div class="text-center mt-3 text-muted small">
        &copy; 2026 Paperclip &bull; Autonomous AI Agent Orchestration
    </div>
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
function switchToTab(tabBtnId) {
    const tabEl = document.getElementById(tabBtnId);
    if (tabEl) {
        bootstrap.Tab.getOrCreateInstance(tabEl).show();
    }
}

function togglePass(inputId, btn) {
    const el = document.getElementById(inputId);
    if (!el) return;
    const isPass = el.type === 'password';
    el.type = isPass ? 'text' : 'password';
    btn.innerHTML = isPass ? '<i class="bi bi-eye-slash"></i>' : '<i class="bi bi-eye"></i>';
}

function validateRegister(form) {
    const p1 = form.password.value;
    const p2 = form.confirmPassword.value;
    if (p1 !== p2) {
        alert('Passwords do not match. Please re-enter.');
        return false;
    }
    return true;
}
</script>
</body>
</html>
