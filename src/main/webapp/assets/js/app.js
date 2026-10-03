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

    // 4. Auto-hide alerts after 5 seconds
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

function parseSimpleMarkdown(markdown) {
    if (!markdown) return '';

    let html = markdown;

    // Escape HTML first to prevent XSS
    html = html.replace(/&/g, '&amp;')
               .replace(/</g, '&lt;')
               .replace(/>/g, '&gt;');

    // Code blocks with syntax backticks
    html = html.replace(/```([a-zA-Z0-9]*)\n([\s\S]*?)```/g, function (match, lang, code) {
        return '<div class="code-preview-block mb-3">' +
               '<div class="d-flex justify-content-between text-muted small pb-2 border-bottom border-secondary mb-2">' +
               '<span><i class="bi bi-code-slash me-1"></i>' + (lang || 'code') + '</span>' +
               '</div><pre class="m-0 text-light"><code>' + code.trim() + '</code></pre></div>';
    });

    // Inline code
    html = html.replace(/`([^`]+)`/g, '<code>$1</code>');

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

    return html;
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
