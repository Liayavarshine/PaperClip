/**
 * Application JavaScript Utilities for AI Agent Organization System
 */

document.addEventListener('DOMContentLoaded', function () {
    // 1. Initialize Theme from Cookie or System
    initTheme();

    // 2. Initialize Sidebar Toggle for Mobile
    const sidebarToggleBtn = document.getElementById('sidebarToggleBtn');
    const sidebar = document.querySelector('.app-sidebar');
    if (sidebarToggleBtn && sidebar) {
        sidebarToggleBtn.addEventListener('click', function () {
            sidebar.classList.toggle('show');
        });
    }

    // 3. Render Markdown content on result containers
    renderMarkdownElements();

    // 4. Personalize sidebar user profile dynamically from session
    updateUserProfileUI();

    // 5. Auto-hide alerts after 5 seconds
    const alerts = document.querySelectorAll('.alert-dismissible');
    alerts.forEach(function (alert) {
        setTimeout(function () {
            const bsAlert = bootstrap.Alert.getOrCreateInstance(alert);
            if (bsAlert) {
                bsAlert.close();
            }
        }, 6000);
    });
});

/**
 * Updates sidebar / navbar user display from session cookies
 */
function updateUserProfileUI() {
    const userName = getCookie('user_name');
    const userRole = getCookie('user_role') || 'Workspace Member';

    if (userName) {
        const decodedName = decodeURIComponent(userName);
        const firstLetter = decodedName.trim().charAt(0).toUpperCase() || 'U';

        // Update sidebar user cards if present
        const userCard = document.querySelector('.sidebar-user-card');
        if (userCard) {
            const avatarCircle = userCard.querySelector('.rounded-circle');
            if (avatarCircle) avatarCircle.textContent = firstLetter;

            const nameEl = userCard.querySelector('.small.fw-semibold');
            if (nameEl) nameEl.textContent = decodedName;

            const roleEl = userCard.querySelector('.text-muted[style*="0.7rem"], .text-muted[style*="font-size: 0.7rem"]');
            if (roleEl) roleEl.textContent = userRole.toUpperCase() === 'ADMIN' ? 'Workspace Admin' : 'Active Member';
        }

        // Attach logout handler to logout links
        const logoutLinks = document.querySelectorAll('a[href="/login.html"][title*="Sign Out"], a[href="/login.html"][title*="Log Out"]');
        logoutLinks.forEach(link => {
            link.addEventListener('click', async (e) => {
                e.preventDefault();
                try {
                    await fetch('/api/logout', { method: 'POST' });
                } catch (ignored) {}
                window.location.href = '/login.html?msg=logged_out';
            });
        });
    }
}

/**
 * Theme initialization and cookie sync
 */
function initTheme() {
    const savedTheme = getCookie('paperclip_theme') || 'dark';
    setTheme(savedTheme, false);

    const themeToggleBtn = document.getElementById('themeToggleBtn');
    if (themeToggleBtn) {
        themeToggleBtn.addEventListener('click', function () {
            const currentTheme = document.documentElement.getAttribute('data-bs-theme') || 'dark';
            const newTheme = (currentTheme === 'dark') ? 'light' : 'dark';
            setTheme(newTheme, true);
        });
    }
}

function setTheme(theme, saveCookie) {
    document.documentElement.setAttribute('data-bs-theme', theme);
    if (saveCookie) {
        setCookie('paperclip_theme', theme, 365);
    }
    const themeIcon = document.getElementById('themeIcon');
    if (themeIcon) {
        if (theme === 'dark') {
            themeIcon.className = 'bi bi-sun-fill text-warning';
        } else {
            themeIcon.className = 'bi bi-moon-stars-fill text-indigo-500';
        }
    }
}

/**
 * Cookie Helper functions
 */
function setCookie(name, value, days) {
    let expires = "";
    if (days) {
        const date = new Date();
        date.setTime(date.getTime() + (days * 24 * 60 * 60 * 1000));
        expires = "; expires=" + date.toUTCString();
    }
    document.cookie = name + "=" + (encodeURIComponent(value) || "") + expires + "; path=/; SameSite=Lax";
}

function getCookie(name) {
    const nameEQ = name + "=";
    const ca = document.cookie.split(';');
    for (let i = 0; i < ca.length; i++) {
        let c = ca[i];
        while (c.charAt(0) === ' ') c = c.substring(1, c.length);
        if (c.indexOf(nameEQ) === 0) return decodeURIComponent(c.substring(nameEQ.length, c.length));
    }
    return null;
}

/**
 * Copy text to clipboard utility
 */
function copyToClipboard(elementId, btn) {
    const textElement = document.getElementById(elementId);
    if (!textElement) return;

    const textToCopy = textElement.innerText || textElement.textContent;
    navigator.clipboard.writeText(textToCopy).then(() => {
        if (btn) {
            const originalHtml = btn.innerHTML;
            btn.innerHTML = '<i class="bi bi-check-lg text-success"></i> Copied!';
            setTimeout(() => {
                btn.innerHTML = originalHtml;
            }, 2000);
        }
    }).catch(err => {
        console.error('Failed to copy: ', err);
    });
}

/**
 * Client-side basic Markdown renderer for AI generated responses
 */
function renderMarkdownElements() {
    const markdownBoxes = document.querySelectorAll('.render-markdown');
    markdownBoxes.forEach(function (box) {
        const raw = box.getAttribute('data-raw') || box.innerHTML;
        box.innerHTML = parseSimpleMarkdown(raw);
    });
}

let previewBlockCounter = 0;

function parseSimpleMarkdown(markdown) {
    if (!markdown) return '';

    let text = markdown;

    // Detect and extract code blocks with special handling for HTML/UI previews
    const codeBlocks = [];
    text = text.replace(/```([a-zA-Z0-9_-]*)\n([\s\S]*?)```/g, function (match, lang, code) {
        const placeholder = `___CODE_BLOCK_${codeBlocks.length}___`;
        codeBlocks.push({ lang: (lang || 'code').toLowerCase(), code: code.trim() });
        return placeholder;
    });

    // Escape HTML in the non-code portions to prevent XSS
    let html = text.replace(/&/g, '&amp;')
                   .replace(/</g, '&lt;')
                   .replace(/>/g, '&gt;');

    // Inline code
    html = html.replace(/`([^`]+)`/g, '<code class="bg-dark text-info px-1 py-0.5 rounded">$1</code>');

    // Headings
    html = html.replace(/^### (.*$)/gim, '<h4 class="fw-bold text-primary mt-3 mb-2">$1</h4>');
    html = html.replace(/^## (.*$)/gim, '<h3 class="fw-bold text-primary mt-3 mb-2">$1</h3>');
    html = html.replace(/^# (.*$)/gim, '<h2 class="fw-bold text-primary mt-3 mb-2">$1</h2>');

    // Blockquotes
    html = html.replace(/^\> (.*$)/gim, '<blockquote class="border-start border-4 border-indigo-500 ps-3 my-2 text-muted fst-italic">$1</blockquote>');

    // Bold & Italic
    html = html.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
    html = html.replace(/\*([^*]+)\*/g, '<em>$1</em>');

    // Bullet lists
    html = html.replace(/^\- (.*$)/gim, '<li class="ms-3 mb-1">$1</li>');

    // Line breaks
    html = html.replace(/\n\n/g, '<p class="mb-2"></p>');

    // Restore and enhance code blocks
    codeBlocks.forEach((block, idx) => {
        const placeholder = `___CODE_BLOCK_${idx}___`;
        const blockId = `preview_block_${++previewBlockCounter}`;
        const escapedCode = block.code.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

        // Check if this is an HTML / Web deliverable
        const isHtml = block.lang === 'html' || block.lang === 'htm' || block.code.includes('<!DOCTYPE html>') || block.code.includes('<html') || (block.code.includes('<div') && block.code.includes('</div>'));

        if (isHtml) {
            // Encode the raw HTML for safe srcdoc embedding
            const encodedForSrcdoc = block.code
                .replace(/&/g, '&amp;')
                .replace(/"/g, '&quot;')
                .replace(/'/g, '&#39;');

            const interactiveWidget = `
<div class="card border border-primary-subtle shadow-sm my-3 rounded-3 overflow-hidden">
    <div class="card-header bg-body-tertiary d-flex flex-wrap justify-content-between align-items-center py-2 px-3 border-bottom">
        <div class="d-flex align-items-center gap-2">
            <span class="badge bg-primary text-white"><i class="bi bi-window-fullscreen me-1"></i>Web Deliverable</span>
            <span class="small fw-semibold text-white">Interactive Deliverable</span>
        </div>
        <ul class="nav nav-pills card-header-pills" id="nav-tabs-${blockId}" role="tablist">
            <li class="nav-item">
                <button class="nav-link active py-1 px-3 small fw-semibold" id="tab-preview-btn-${blockId}" data-bs-toggle="tab" data-bs-target="#tab-preview-${blockId}" type="button" role="tab">
                    <i class="bi bi-play-circle-fill me-1 text-success"></i>Live Preview
                </button>
            </li>
            <li class="nav-item">
                <button class="nav-link py-1 px-3 small fw-semibold" id="tab-code-btn-${blockId}" data-bs-toggle="tab" data-bs-target="#tab-code-${blockId}" type="button" role="tab">
                    <i class="bi bi-code-slash me-1"></i>HTML Source
                </button>
            </li>
        </ul>
    </div>
    <div class="tab-content" id="nav-tabContent-${blockId}">
        <div class="tab-pane fade show active" id="tab-preview-${blockId}" role="tabpanel">
            <div class="p-2 bg-white">
                <iframe id="iframe-${blockId}" 
                        sandbox="allow-scripts allow-modals allow-forms allow-same-origin"
                        srcdoc="${encodedForSrcdoc}" 
                        style="width: 100%; height: 480px; border: 1px solid #e2e8f0; border-radius: 6px; background: #ffffff;"
                        loading="lazy"></iframe>
            </div>
            <div class="d-flex justify-content-between align-items-center px-3 py-1 bg-body-secondary small text-muted">
                <span><i class="bi bi-shield-check text-success me-1"></i>Live preview rendered in isolated sandbox</span>
                <button type="button" class="btn btn-link btn-sm text-decoration-none p-0 text-primary" onclick="openFullscreenPreview('${blockId}')">
                    <i class="bi bi-arrows-fullscreen me-1"></i>Open in New Window
                </button>
            </div>
        </div>
        <div class="tab-pane fade" id="tab-code-${blockId}" role="tabpanel">
            <div class="p-3 bg-dark text-light overflow-auto" style="max-height: 480px;">
                <pre class="m-0 font-monospace small"><code class="language-html">${escapedCode}</code></pre>
            </div>
        </div>
    </div>
</div>`;
            html = html.replace(placeholder, interactiveWidget);
        } else {
            // Standard code block
            const standardBlock = `
<div class="code-preview-block mb-3 border rounded-2 overflow-hidden bg-dark">
    <div class="d-flex justify-content-between text-muted small py-1 px-3 bg-body-tertiary border-bottom">
        <span><i class="bi bi-file-code me-1 text-primary"></i>${block.lang}</span>
    </div>
    <div class="p-3 overflow-auto" style="max-height: 420px;">
        <pre class="m-0 text-light font-monospace small"><code>${escapedCode}</code></pre>
    </div>
</div>`;
            html = html.replace(placeholder, standardBlock);
        }
    });

    return html;
}

/**
 * Open live HTML preview in a dedicated full browser tab
 */
function openFullscreenPreview(blockId) {
    const iframe = document.getElementById(`iframe-${blockId}`);
    if (!iframe) return;
    const content = iframe.getAttribute('srcdoc') || iframe.srcdoc;
    const newWindow = window.open('', '_blank');
    if (newWindow) {
        newWindow.document.open();
        newWindow.document.write(content);
        newWindow.document.close();
    }
}


/**
 * Safe fetch JSON wrapper with user-friendly error guidance
 */
async function fetchJsonSafe(url, options) {
    let res;
    try {
        res = await fetch(url, options);
    } catch (netErr) {
        console.error('Connection failure:', netErr);
        throw new Error("We're having trouble connecting right now. Please check your connection and try again.");
    }

    const contentType = res.headers.get('content-type') || '';
    if (!res.ok) {
        let msg = "Something went wrong on our side. Please try again later.";
        try {
            const err = await res.json();
            if (err && (err.error || err.message)) msg = err.error || err.message;
        } catch (e) {
            console.error('Server status error:', res.status);
        }
        throw new Error(msg);
    }

    if (!contentType.includes('application/json')) {
        console.error('Unexpected content-type received:', contentType);
        throw new Error("We couldn't process this request right now. Please try again.");
    }

    return res.json();
}
