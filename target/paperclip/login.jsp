<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="${not empty currentTheme ? currentTheme : 'dark'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | Paperclip AI Agent Orchestrator</title>
    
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

<div class="container" style="max-width: 440px;">
    <div class="text-center mb-4">
        <div class="brand-icon-box mx-auto mb-3" style="width: 54px; height: 54px; font-size: 1.75rem;">
            <i class="bi bi-cpu-fill"></i>
        </div>
        <h3 class="fw-bold m-0">PaperClip AI</h3>
        <p class="text-muted small mt-1">Virtual Agent Organization &amp; Task Orchestration</p>
    </div>

    <div class="card-surface p-4 shadow-lg border">
        <h5 class="fw-bold mb-3 text-center">Administrator Sign In</h5>

        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger py-2 small d-flex align-items-center" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2 fs-6"></i>
                <div>${errorMessage}</div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'auth_required'}">
            <div class="alert alert-warning py-2 small d-flex align-items-center" role="alert">
                <i class="bi bi-shield-lock-fill me-2 fs-6"></i>
                <div>Please sign in to access protected orchestration features.</div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'logged_out'}">
            <div class="alert alert-info py-2 small d-flex align-items-center" role="alert">
                <i class="bi bi-info-circle-fill me-2 fs-6"></i>
                <div>You have been logged out securely.</div>
            </div>
        </c:if>

        <form action="${pageContext.request.contextPath}/login" method="POST">
            <div class="mb-3">
                <label class="form-label" for="username">Username</label>
                <div class="input-group">
                    <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-person"></i></span>
                    <input type="text" class="form-control border-start-0" id="username" name="username" 
                           placeholder="Enter username" required autofocus 
                           value="${not empty rememberedUsername ? rememberedUsername : 'admin'}">
                </div>
            </div>

            <div class="mb-3">
                <div class="d-flex justify-content-between align-items-center">
                    <label class="form-label" for="password">Password</label>
                    <small class="text-muted" style="font-size: 0.75rem;">Default: admin123</small>
                </div>
                <div class="input-group">
                    <span class="input-group-text bg-body-tertiary border-end-0"><i class="bi bi-key"></i></span>
                    <input type="password" class="form-control border-start-0" id="password" name="password" 
                           placeholder="Enter password" required value="admin123">
                </div>
            </div>

            <div class="d-flex justify-content-between align-items-center mb-4">
                <div class="form-check">
                    <input class="form-check-input" type="checkbox" id="rememberMe" name="rememberMe" 
                           ${not empty isRemembered and isRemembered ? 'checked' : 'checked'}>
                    <label class="form-check-label small" for="rememberMe">
                        Remember username <span class="badge bg-secondary-subtle text-secondary" style="font-size: 0.65rem;">Cookie</span>
                    </label>
                </div>
                <a href="${pageContext.request.contextPath}/settings?action=toggle-theme" class="text-decoration-none small text-muted">
                    <i class="bi bi-circle-half me-1"></i> Toggle Theme
                </a>
            </div>

            <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold shadow-sm">
                Sign In to Workspace &rarr;
            </button>
        </form>

        <div class="mt-4 pt-3 border-top text-center text-muted small">
            <div><i class="bi bi-mortarboard-fill me-1 text-primary"></i> <strong>College Demonstration Mode</strong></div>
            <div class="mt-1" style="font-size: 0.75rem;">Pre-configured Demo Account: <code>admin</code> / <code>admin123</code></div>
        </div>
    </div>

    <div class="text-center mt-3 text-muted small">
        &copy; 2026 AI Agent Orchestration System &bull; Java / JSP / Tomcat 10.1
    </div>
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
