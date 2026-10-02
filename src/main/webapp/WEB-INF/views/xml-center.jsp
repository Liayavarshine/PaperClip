<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<c:set var="pageTitle" value="AJAX &amp; XML Concept Hub" />
<c:set var="pageHeading" value="AJAX &amp; XML Architecture Hub" />
<c:set var="activePage" value="xml-center" />
<jsp:include page="common/header.jsp" />
<jsp:include page="common/sidebar.jsp" />

<div class="app-main">
    <jsp:include page="common/navbar.jsp" />

    <main class="content-body">
        <!-- Toast / Alerts -->
        <c:if test="${param.msg == 'xml_imported'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-filetype-xml me-2"></i> <strong>XML Import Successful:</strong> Task successfully parsed via Java DOM Parser and stored in Supabase (Task ID: ${param.taskId})!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> ${errorMessage}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
            <div>
                <h4 class="fw-bold m-0"><i class="bi bi-filetype-xml text-primary me-2"></i>AJAX &amp; XML Implementation Hub</h4>
                <p class="text-muted small m-0">Demonstrating Asynchronous JavaScript and XML (AJAX), Java DOM Parser, and RESTful XML data feeds.</p>
            </div>
            <div>
                <a href="${pageContext.request.contextPath}/api/xml/agents" target="_blank" class="btn btn-outline-primary btn-sm">
                    <i class="bi bi-box-arrow-up-right me-1"></i> Open Raw Agents XML Feed
                </a>
            </div>
        </div>

        <!-- 3 Feature Tabs -->
        <ul class="nav nav-pills mb-4" id="xmlTabs" role="tablist">
            <li class="nav-item">
                <button class="nav-link active fw-semibold" id="ajax-read-tab" data-bs-toggle="pill" data-bs-target="#ajax-read-pane" type="button">
                    <i class="bi bi-arrow-repeat me-1"></i> 1. Live AJAX + XML Telemetry
                </button>
            </li>
            <li class="nav-item">
                <button class="nav-link fw-semibold" id="ajax-exec-tab" data-bs-toggle="pill" data-bs-target="#ajax-exec-pane" type="button">
                    <i class="bi bi-play-circle-fill me-1"></i> 2. Async Agent Run (AJAX)
                </button>
            </li>
            <li class="nav-item">
                <button class="nav-link fw-semibold" id="xml-dom-tab" data-bs-toggle="pill" data-bs-target="#xml-dom-pane" type="button">
                    <i class="bi bi-file-earmark-code me-1"></i> 3. Java DOM XML Parser
                </button>
            </li>
        </ul>

        <div class="tab-content" id="xmlTabsContent">
            <!-- TAB 1: Live AJAX XML Telemetry -->
            <div class="tab-pane fade show active" id="ajax-read-pane" role="tabpanel">
                <div class="row g-4">
                    <div class="col-lg-6">
                        <div class="card-surface p-4 h-100">
                            <h5 class="fw-bold mb-2"><i class="bi bi-cpu text-primary me-2"></i>Live XMLHttpRequest Poller</h5>
                            <p class="text-muted small mb-3">
                                Click the button below to initiate a real <code>XMLHttpRequest</code> from your browser.
                                It calls <code>/api/xml/agents</code>, parses the XML tree using JavaScript DOM (<code>xhr.responseXML</code>),
                                and updates the live UI without a page reload.
                            </p>

                            <div class="d-flex gap-2 mb-3">
                                <button type="button" class="btn btn-primary btn-sm" onclick="fetchAgentsViaAjaxXml()">
                                    <i class="bi bi-arrow-clockwise me-1"></i> Fetch Agents via AJAX
                                </button>
                                <button type="button" class="btn btn-outline-secondary btn-sm" onclick="fetchTasksViaAjaxXml()">
                                    <i class="bi bi-list-check me-1"></i> Fetch Tasks via AJAX
                                </button>
                            </div>

                            <!-- Live parsed output container -->
                            <div id="ajaxLiveStatus" class="alert alert-secondary py-2 small mb-3">
                                <i class="bi bi-info-circle me-1"></i> Ready. Click a button to send an asynchronous XML request.
                            </div>

                            <div id="ajaxParsedContainer" class="table-responsive" style="max-height: 320px; overflow-y: auto;">
                                <!-- Dynamically populated by JS XML DOM reader -->
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-6">
                        <div class="card-surface p-4 h-100">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <h6 class="fw-bold m-0"><i class="bi bi-code-slash text-success me-2"></i>Raw XML Response Inspector</h6>
                                <span class="badge bg-secondary-subtle text-secondary font-monospace" style="font-size: 0.7rem;">application/xml</span>
                            </div>
                            <p class="text-muted small mb-2">Shows the exact XML document returned by the Servlet:</p>
                            
                            <pre id="rawXmlViewer" class="bg-dark text-light p-3 rounded-2 small font-monospace m-0" style="max-height: 400px; overflow-y: auto;">&lt;!-- Click 'Fetch Agents' to inspect live XML tree --&gt;</pre>
                        </div>
                    </div>
                </div>
            </div>

            <!-- TAB 2: Async Agent Execution via AJAX with XML response -->
            <div class="tab-pane fade" id="ajax-exec-pane" role="tabpanel">
                <div class="card-surface p-4">
                    <div class="row g-4">
                        <div class="col-lg-5">
                            <h5 class="fw-bold mb-2"><i class="bi bi-lightning-charge-fill text-warning me-2"></i>Asynchronous "Run Agent" (AJAX)</h5>
                            <p class="text-muted small mb-3">
                                Executes the assigned AI Agent persona in the background without reloading the page.
                                The servlet returns an XML payload containing execution statistics and generated markdown.
                            </p>

                            <div class="mb-3">
                                <label class="form-label small fw-semibold" for="ajaxTaskIdSelect">Select Task to Execute</label>
                                <select class="form-select" id="ajaxTaskIdSelect">
                                    <c:forEach var="t" items="${tasks}">
                                        <option value="${t.taskId}">
                                            #${t.taskId} - ${t.title} (${t.assignedAgentName != null ? t.assignedAgentName : 'Unassigned'})
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>

                            <button type="button" id="btnRunAgentAjax" class="btn btn-primary w-100 fw-semibold py-2" onclick="executeAgentViaAjaxXml()">
                                <i class="bi bi-play-fill me-1"></i> Execute AI Agent via AJAX
                            </button>

                            <div id="ajaxExecSpinner" class="text-center py-3 d-none">
                                <div class="spinner-border text-primary spinner-border-sm" role="status"></div>
                                <span class="ms-2 small text-muted">Running AI Agent asynchronously... Please wait...</span>
                            </div>

                            <div id="ajaxExecAlert" class="mt-3 d-none"></div>
                        </div>

                        <div class="col-lg-7">
                            <h6 class="fw-bold mb-2"><i class="bi bi-file-earmark-check text-success me-2"></i>Live Result (Parsed from XML CDATA)</h6>
                            <div class="p-3 mb-2 rounded-2 bg-body-tertiary small d-flex justify-content-between text-muted" id="ajaxTelemetryBar">
                                <span>Agent: <strong id="resAgent">&mdash;</strong></span>
                                <span>Tokens: <strong id="resTokens">&mdash;</strong></span>
                                <span>Cost: <strong id="resCost">&mdash;</strong></span>
                            </div>

                            <div id="ajaxResultOutput" class="p-3 rounded-2 border bg-body-tertiary small markdown-result" style="min-height: 250px; max-height: 380px; overflow-y: auto;">
                                <span class="text-muted fst-italic">Generated output will appear here via AJAX DOM injection...</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- TAB 3: Java DOM XML Parser Import -->
            <div class="col-lg-12 tab-pane fade" id="xml-dom-pane" role="tabpanel">
                <div class="card-surface p-4">
                    <div class="row g-4">
                        <div class="col-lg-7">
                            <h5 class="fw-bold mb-2"><i class="bi bi-file-earmark-arrow-up text-primary me-2"></i>Java DOM Parser (Task Import)</h5>
                            <p class="text-muted small mb-3">
                                This form submits an XML string to <code>XmlCenterServlet</code>. The servlet parses the document using
                                Java's <code>javax.xml.parsers.DocumentBuilderFactory</code>, validates nodes, and creates a new task in Supabase.
                            </p>

                            <form action="${pageContext.request.contextPath}/xml-center" method="POST">
                                <input type="hidden" name="action" value="import_xml">

                                <div class="mb-3">
                                    <label class="form-label small fw-semibold">Task XML Payload to Parse</label>
                                    <textarea class="form-control font-monospace small" name="xmlPayload" rows="9" required><taskImport>
  <title>Implement OAuth Login with Supabase</title>
  <description>Configure Supabase Auth to enable student single sign-on with Google and GitHub credentials.</description>
  <projectId>1</projectId>
  <assignedAgentId>3</assignedAgentId>
  <priority>HIGH</priority>
</taskImport></textarea>
                                </div>

                                <button type="submit" class="btn btn-success fw-semibold">
                                    <i class="bi bi-check2-circle me-1"></i> Parse &amp; Insert into Supabase
                                </button>
                            </form>
                        </div>

                        <div class="col-lg-5">
                            <div class="p-3 rounded-2 bg-body-tertiary border h-100">
                                <h6 class="fw-bold mb-2"><i class="bi bi-book text-info me-2"></i>Viva Theory &amp; Concepts</h6>
                                <ul class="small text-muted ps-3 mb-0" style="line-height: 1.7;">
                                    <li><strong>AJAX (Asynchronous JavaScript and XML)</strong>: Uses the browser's <code>XMLHttpRequest</code> object to exchange data with a server without reloading the full page.</li>
                                    <li><strong>XML (eXtensible Markup Language)</strong>: Hierarchical tag-based markup standard for structured data interchange.</li>
                                    <li><strong>DOM Parser</strong>: Tree-based in-memory parser (<code>DocumentBuilderFactory</code>) that loads the complete XML hierarchy into memory for random-access manipulation.</li>
                                    <li><strong>CDATA Section</strong>: Character Data blocks (<code>&lt;![CDATA[ ... ]]&gt;</code>) prevent special characters like <code>&lt;</code>, <code>&gt;</code>, and <code>&amp;</code> from breaking XML parsing.</li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>

<script>
/**
 * AJAX + XML JavaScript functions using native XMLHttpRequest
 */
function fetchAgentsViaAjaxXml() {
    const statusDiv = document.getElementById('ajaxLiveStatus');
    const container = document.getElementById('ajaxParsedContainer');
    const xmlViewer = document.getElementById('rawXmlViewer');

    statusDiv.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Sending AJAX XMLHttpRequest to /api/xml/agents...';

    const xhr = new XMLHttpRequest();
    xhr.open('GET', '${pageContext.request.contextPath}/api/xml/agents', true);

    xhr.onreadystatechange = function () {
        if (xhr.readyState === 4) {
            if (xhr.status === 200) {
                const xmlDoc = xhr.responseXML;
                xmlViewer.textContent = xhr.responseText;

                if (!xmlDoc) {
                    statusDiv.className = 'alert alert-danger py-2 small mb-3';
                    statusDiv.textContent = 'Error: Response is not valid XML.';
                    return;
                }

                // Parse XML DOM nodes using getElementsByTagName
                const agents = xmlDoc.getElementsByTagName('agent');
                let html = '<table class="table table-sm table-hover align-middle mb-0"><thead class="table-light"><tr><th>ID</th><th>Agent Name</th><th>Role</th><th>Budget</th><th>Status</th></tr></thead><tbody>';

                for (let i = 0; i < agents.length; i++) {
                    const id = agents[i].getAttribute('id');
                    const status = agents[i].getAttribute('status');
                    const name = agents[i].getElementsByTagName('name')[0].textContent;
                    const role = agents[i].getElementsByTagName('role')[0].textContent;
                    const used = agents[i].getElementsByTagName('usedBudget')[0].textContent;
                    const monthly = agents[i].getElementsByTagName('monthlyBudget')[0].textContent;

                    html += '<tr>' +
                        '<td><span class="badge bg-secondary-subtle text-secondary">#' + id + '</span></td>' +
                        '<td class="fw-bold small">' + name + '</td>' +
                        '<td class="small text-muted">' + role + '</td>' +
                        '<td class="small">₹' + used + ' / ₹' + monthly + '</td>' +
                        '<td><span class="badge ' + (status === 'ACTIVE' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger') + '">' + status + '</span></td>' +
                        '</tr>';
                }
                html += '</tbody></table>';

                container.innerHTML = html;
                statusDiv.className = 'alert alert-success py-2 small mb-3';
                statusDiv.innerHTML = '<i class="bi bi-check-circle-fill me-1"></i> AJAX Success! Parsed ' + agents.length + ' agent nodes from live XML response.';
            } else {
                statusDiv.className = 'alert alert-danger py-2 small mb-3';
                statusDiv.textContent = 'AJAX Request Failed with HTTP ' + xhr.status;
            }
        }
    };
    xhr.send();
}

function fetchTasksViaAjaxXml() {
    const statusDiv = document.getElementById('ajaxLiveStatus');
    const container = document.getElementById('ajaxParsedContainer');
    const xmlViewer = document.getElementById('rawXmlViewer');

    statusDiv.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Sending AJAX XMLHttpRequest to /api/xml/tasks...';

    const xhr = new XMLHttpRequest();
    xhr.open('GET', '${pageContext.request.contextPath}/api/xml/tasks', true);

    xhr.onreadystatechange = function () {
        if (xhr.readyState === 4 && xhr.status === 200) {
            const xmlDoc = xhr.responseXML;
            xmlViewer.textContent = xhr.responseText;

            const tasks = xmlDoc.getElementsByTagName('task');
            let html = '<table class="table table-sm table-hover align-middle mb-0"><thead class="table-light"><tr><th>ID</th><th>Task Title</th><th>Priority</th><th>Status</th></tr></thead><tbody>';

            for (let i = 0; i < tasks.length; i++) {
                const id = tasks[i].getAttribute('id');
                const priority = tasks[i].getAttribute('priority');
                const status = tasks[i].getAttribute('status');
                const title = tasks[i].getElementsByTagName('title')[0].textContent;

                html += '<tr>' +
                    '<td>#' + id + '</td>' +
                    '<td class="fw-semibold small">' + title + '</td>' +
                    '<td><span class="badge priority-' + priority.toLowerCase() + '">' + priority + '</span></td>' +
                    '<td><span class="badge badge-status status-' + status.toLowerCase() + '">' + status + '</span></td>' +
                    '</tr>';
            }
            html += '</tbody></table>';

            container.innerHTML = html;
            statusDiv.className = 'alert alert-success py-2 small mb-3';
            statusDiv.innerHTML = '<i class="bi bi-check-circle-fill me-1"></i> Parsed ' + tasks.length + ' task nodes from XML.';
        }
    };
    xhr.send();
}

function executeAgentViaAjaxXml() {
    const taskId = document.getElementById('ajaxTaskIdSelect').value;
    const spinner = document.getElementById('ajaxExecSpinner');
    const btn = document.getElementById('btnRunAgentAjax');
    const alertBox = document.getElementById('ajaxExecAlert');
    const outBox = document.getElementById('ajaxResultOutput');

    btn.disabled = true;
    spinner.classList.remove('d-none');
    alertBox.className = 'mt-3 d-none';

    const xhr = new XMLHttpRequest();
    xhr.open('POST', '${pageContext.request.contextPath}/api/ajax/run-agent', true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');

    xhr.onreadystatechange = function () {
        if (xhr.readyState === 4) {
            btn.disabled = false;
            spinner.classList.add('d-none');

            if (xhr.status === 200) {
                const xml = xhr.responseXML;
                if (!xml) {
                    alertBox.className = 'alert alert-danger py-2 small mt-3';
                    alertBox.textContent = 'Invalid XML received from server.';
                    return;
                }

                const resultNode = xml.getElementsByTagName('executionResult')[0];
                const isSuccess = resultNode.getAttribute('success') === 'true';

                if (isSuccess) {
                    const agentName = resultNode.getElementsByTagName('agentName')[0].textContent;
                    const tokens = resultNode.getElementsByTagName('tokensUsed')[0].textContent;
                    const cost = resultNode.getElementsByTagName('cost')[0].textContent;
                    const content = resultNode.getElementsByTagName('content')[0].textContent;

                    document.getElementById('resAgent').textContent = agentName;
                    document.getElementById('resTokens').textContent = tokens;
                    document.getElementById('resCost').textContent = '₹' + cost;

                    outBox.innerHTML = parseSimpleMarkdown(content);

                    alertBox.className = 'alert alert-success py-2 small mt-3';
                    alertBox.innerHTML = '<i class="bi bi-check-circle-fill me-1"></i> AI Agent executed via AJAX! Result received and parsed from XML.';
                } else {
                    const error = resultNode.getElementsByTagName('error')[0].textContent;
                    alertBox.className = 'alert alert-danger py-2 small mt-3';
                    alertBox.innerHTML = '<i class="bi bi-exclamation-triangle-fill me-1"></i> <strong>Error:</strong> ' + error;
                }
            } else {
                alertBox.className = 'alert alert-danger py-2 small mt-3';
                alertBox.textContent = 'AJAX Request Failed with HTTP ' + xhr.status;
            }
        }
    };
    xhr.send('taskId=' + encodeURIComponent(taskId));
}
</script>

<jsp:include page="common/footer.jsp" />
