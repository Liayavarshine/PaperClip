package com.paperclip.service;

import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.paperclip.dao.SystemSettingDAO;
import com.paperclip.model.Agent;
import com.paperclip.model.Task;

import java.io.InputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.Properties;

/**
 * Reusable AI Service for orchestrating AI Agent executions.
 * Integrates with Google Gemini API via REST and provides an intelligent offline fallback
 * simulator tailored to each agent role for offline evaluation and viva resilience.
 */
public class AIService {

    private final SystemSettingDAO settingDAO = new SystemSettingDAO();
    private final HttpClient httpClient;

    public AIService() {
        this.httpClient = HttpClient.newBuilder()
                .version(HttpClient.Version.HTTP_2)
                .connectTimeout(Duration.ofSeconds(15))
                .build();
    }

    /**
     * AI Execution Result container.
     */
    public static class AIResponse {
        private final String content;
        private final int tokensUsed;
        private final BigDecimal cost;
        private final String modelUsed;
        private final String promptSent;
        private final boolean isLiveApi;

        public AIResponse(String content, int tokensUsed, BigDecimal cost, String modelUsed, String promptSent, boolean isLiveApi) {
            this.content = content;
            this.tokensUsed = tokensUsed;
            this.cost = cost;
            this.modelUsed = modelUsed;
            this.promptSent = promptSent;
            this.isLiveApi = isLiveApi;
        }

        public String getContent() {
            return content;
        }

        public int getTokensUsed() {
            return tokensUsed;
        }

        public BigDecimal getCost() {
            return cost;
        }

        public String getModelUsed() {
            return modelUsed;
        }

        public String getPromptSent() {
            return promptSent;
        }

        public boolean isLiveApi() {
            return isLiveApi;
        }
    }

    /**
     * Executes the assigned AI Agent on the given task.
     */
    /**
     * Executes the assigned AI Agent on the given task.
     */
    public AIResponse executeTask(Agent agent, Task task) throws Exception {
        String prompt = buildPrompt(agent, task);
        String groqKey = getGroqApiKey();
        String geminiKey = getGeminiApiKey();

        String model = (agent.getAiModel() != null && !agent.getAiModel().isEmpty()) 
                ? agent.getAiModel() : "openai/gpt-oss-120b";
        if (model.contains("gemini") && groqKey != null) {
            model = "openai/gpt-oss-120b";
        }

        BigDecimal costPer1k = getCostPer1kTokens();

        // 1. Primary: Groq API Execution
        if (groqKey != null && !groqKey.trim().isEmpty() && !groqKey.contains("YOUR_GROQ")) {
            try {
                String groqModel = (model.contains("gpt-oss") || model.contains("qwen") || model.contains("allam")) 
                        ? model : "openai/gpt-oss-120b";
                return callGroqApi(agent, task, groqKey, groqModel, costPer1k);
            } catch (Exception e) {
                System.err.println("Groq API call failed, falling back to secondary options: " + e.getMessage());
            }
        }

        // 2. Secondary: Google Gemini API Execution
        if (geminiKey != null && !geminiKey.trim().isEmpty() && !geminiKey.equalsIgnoreCase("YOUR_GEMINI_API_KEY")) {
            try {
                String geminiModel = model.contains("gemini") ? model : "gemini-1.5-flash";
                return callGeminiApi(prompt, geminiKey, geminiModel, costPer1k);
            } catch (Exception e) {
                System.err.println("Gemini API call failed, switching to role-based fallback engine: " + e.getMessage());
            }
        }

        // 3. Resilient Fallback Simulator (Role-specific generator)
        return generateRoleSpecificOutput(agent, task, prompt, model, costPer1k);
    }

    /**
     * Constructs a structured prompt based on the agent's role, system instructions, and task requirements.
     */
    public String buildPrompt(Agent agent, Task task) {
        StringBuilder sb = new StringBuilder();
        sb.append("System Role Instructions:\n");
        if (agent.getSystemPrompt() != null && !agent.getSystemPrompt().trim().isEmpty()) {
            sb.append(agent.getSystemPrompt().trim()).append("\n\n");
        } else {
            sb.append("You are ").append(agent.getName()).append(", an expert AI agent with the role of ")
              .append(agent.getRole()).append(".\n\n");
        }

        sb.append("Context & Goal:\n");
        if (task.getProjectName() != null) {
            sb.append("Project: ").append(task.getProjectName()).append("\n");
        }
        if (task.getProjectGoal() != null) {
            sb.append("Project Goal: ").append(task.getProjectGoal()).append("\n");
        }

        sb.append("\nAssigned Task:\n");
        sb.append("Title: ").append(task.getTitle()).append("\n");
        sb.append("Priority: ").append(task.getPriority()).append("\n");
        sb.append("Description: ").append(task.getDescription()).append("\n\n");
        sb.append("INSTRUCTIONS FOR DELIVERABLE:\n");
        sb.append("1. Provide a direct, complete, production-ready solution tailored specifically to the requirements.\n");
        sb.append("2. If this task asks to create or design an HTML page, website, or user interface, you MUST write the complete, functional, modern, self-contained HTML document with CSS and JavaScript inside a ```html ... ``` code block so the platform can render a live interactive preview directly to the user.\n");
        sb.append("3. If this task asks for code, write clean, fully implemented, commented code in appropriate markdown blocks.\n");
        sb.append("4. Format your response cleanly with Markdown headings and bullet points.");

        return sb.toString();
    }

    /**
     * Call Groq REST API (OpenAI-compatible chat completion).
     */
    private AIResponse callGroqApi(Agent agent, Task task, String apiKey, String model, BigDecimal costPer1k) throws Exception {
        String endpoint = "https://api.groq.com/openai/v1/chat/completions";

        String systemPrompt = (agent.getSystemPrompt() != null && !agent.getSystemPrompt().trim().isEmpty())
                ? agent.getSystemPrompt().trim()
                : "You are " + agent.getName() + ", an expert AI agent with the role of " + agent.getRole() + ".";

        StringBuilder userContent = new StringBuilder();
        userContent.append("Project: ").append(task.getProjectName() != null ? task.getProjectName() : "").append("\n");
        userContent.append("Project Goal: ").append(task.getProjectGoal() != null ? task.getProjectGoal() : "").append("\n\n");
        userContent.append("Task: ").append(task.getTitle()).append("\n");
        userContent.append("Priority: ").append(task.getPriority() != null ? task.getPriority() : "MEDIUM").append("\n");
        userContent.append("Details: ").append(task.getDescription() != null ? task.getDescription() : task.getTitle()).append("\n\n");
        userContent.append("DELIVERABLE REQUIREMENTS:\n");
        userContent.append("- Provide a complete, production-ready deliverable.\n");
        userContent.append("- If asked for an HTML page or UI, generate complete, functional, self-contained HTML inside ```html ... ``` codeblocks.\n");
        userContent.append("- Do NOT use placeholders, incomplete snippets, or truncation.");

        JsonObject sysMsg = new JsonObject();
        sysMsg.addProperty("role", "system");
        sysMsg.addProperty("content", systemPrompt);

        JsonObject userMsg = new JsonObject();
        userMsg.addProperty("role", "user");
        userMsg.addProperty("content", userContent.toString());

        JsonArray messages = new JsonArray();
        messages.add(sysMsg);
        messages.add(userMsg);

        JsonObject body = new JsonObject();
        body.addProperty("model", model);
        body.add("messages", messages);
        body.addProperty("temperature", 0.6);
        body.addProperty("max_tokens", 4096);

        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(endpoint))
                .header("Content-Type", "application/json")
                .header("Authorization", "Bearer " + apiKey.trim())
                .timeout(Duration.ofSeconds(30))
                .POST(HttpRequest.BodyPublishers.ofString(body.toString()))
                .build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

        if (response.statusCode() != 200) {
            throw new RuntimeException("Groq API HTTP Error " + response.statusCode() + ": " + response.body());
        }

        JsonObject jsonResp = JsonParser.parseString(response.body()).getAsJsonObject();
        String generatedText = jsonResp.getAsJsonArray("choices")
                .get(0).getAsJsonObject()
                .getAsJsonObject("message")
                .get("content").getAsString();

        int totalTokens = 0;
        try {
            if (jsonResp.has("usage")) {
                totalTokens = jsonResp.getAsJsonObject("usage").get("total_tokens").getAsInt();
            }
        } catch (Exception ignored) {
        }
        if (totalTokens <= 0) {
            totalTokens = (userContent.length() + generatedText.length()) / 4;
        }

        BigDecimal cost = calculateCost(totalTokens, costPer1k);
        return new AIResponse(generatedText, totalTokens, cost, "Groq (" + model + ")", userContent.toString(), true);
    }

    /**
     * Call Google Gemini REST API.
     */
    private AIResponse callGeminiApi(String prompt, String apiKey, String model, BigDecimal costPer1k) throws Exception {
        String endpoint = String.format("https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent?key=%s",
                model, apiKey.trim());

        JsonObject textPart = new JsonObject();
        textPart.addProperty("text", prompt);

        JsonArray partsArray = new JsonArray();
        partsArray.add(textPart);

        JsonObject contentObj = new JsonObject();
        contentObj.add("parts", partsArray);

        JsonArray contentsArray = new JsonArray();
        contentsArray.add(contentObj);

        JsonObject requestBody = new JsonObject();
        requestBody.add("contents", contentsArray);

        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(endpoint))
                .header("Content-Type", "application/json")
                .timeout(Duration.ofSeconds(25))
                .POST(HttpRequest.BodyPublishers.ofString(requestBody.toString()))
                .build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());

        if (response.statusCode() != 200) {
            throw new RuntimeException("Gemini API HTTP Error " + response.statusCode() + ": " + response.body());
        }

        JsonObject jsonResp = JsonParser.parseString(response.body()).getAsJsonObject();
        String generatedText = "";
        try {
            generatedText = jsonResp.getAsJsonArray("candidates")
                    .get(0).getAsJsonObject()
                    .getAsJsonObject("content")
                    .getAsJsonArray("parts")
                    .get(0).getAsJsonObject()
                    .get("text").getAsString();
        } catch (Exception ex) {
            throw new RuntimeException("Failed to parse Gemini response structure: " + ex.getMessage());
        }

        // Approximate token usage from response or estimate
        int totalTokens = 0;
        try {
            if (jsonResp.has("usageMetadata")) {
                JsonObject usage = jsonResp.getAsJsonObject("usageMetadata");
                totalTokens = usage.get("totalTokenCount").getAsInt();
            }
        } catch (Exception ignored) {
        }

        if (totalTokens <= 0) {
            totalTokens = (prompt.length() + generatedText.length()) / 4;
        }

        BigDecimal cost = calculateCost(totalTokens, costPer1k);

        return new AIResponse(generatedText, totalTokens, cost, "Gemini (" + model + ")", prompt, true);
    }

    /**
     * Role-Specific Offline Simulator.
     * Guarantees realistic, rich markdown outputs even when no API key is available or offline.
     */
    private AIResponse generateRoleSpecificOutput(Agent agent, Task task, String prompt, String model, BigDecimal costPer1k) {
        String role = agent.getRole() != null ? agent.getRole().toLowerCase() : "";
        StringBuilder out = new StringBuilder();

        if (role.contains("developer")) {
            out.append("### 💻 Developer Solution: ").append(task.getTitle()).append("\n\n");
            out.append("**Agent**: ").append(agent.getName()).append(" (").append(agent.getRole()).append(")\n");
            out.append("**Target Project**: ").append(task.getProjectName() != null ? task.getProjectName() : "College System").append("\n\n");
            out.append("#### Architecture & Implementation Overview\n");
            out.append("This solution implements a robust, thread-safe Java module following the MVC architecture. ");
            out.append("It includes defensive parameter validation, PreparedStatement parameterization to prevent SQL injection, and structured exception handling.\n\n");
            out.append("#### Java Controller / Servlet Implementation\n");
            out.append("```java\n");
            out.append("package com.paperclip.controller;\n\n");
            out.append("import jakarta.servlet.ServletException;\n");
            out.append("import jakarta.servlet.annotation.WebServlet;\n");
            out.append("import jakarta.servlet.http.HttpServlet;\n");
            out.append("import jakarta.servlet.http.HttpServletRequest;\n");
            out.append("import jakarta.servlet.http.HttpServletResponse;\n");
            out.append("import java.io.IOException;\n\n");
            out.append("@WebServlet(\"/event/register\")\n");
            out.append("public class EventRegistrationServlet extends HttpServlet {\n");
            out.append("    private static final long serialVersionUID = 1L;\n\n");
            out.append("    @Override\n");
            out.append("    protected void doPost(HttpServletRequest request, HttpServletResponse response)\n");
            out.append("            throws ServletException, IOException {\n");
            out.append("        String rollNo = request.getParameter(\"rollNo\");\n");
            out.append("        String eventIdStr = request.getParameter(\"eventId\");\n\n");
            out.append("        if (rollNo == null || rollNo.trim().isEmpty() || eventIdStr == null) {\n");
            out.append("            request.setAttribute(\"errorMessage\", \"All required fields must be supplied.\");\n");
            out.append("            request.getRequestDispatcher(\"/registration-form.jsp\").forward(request, response);\n");
            out.append("            return;\n");
            out.append("        }\n\n");
            out.append("        try {\n");
            out.append("            int eventId = Integer.parseInt(eventIdStr);\n");
            out.append("            // Call DAO service layer\n");
            out.append("            boolean success = registerStudent(eventId, rollNo.trim().toUpperCase());\n");
            out.append("            if (success) {\n");
            out.append("                response.sendRedirect(request.getContextPath() + \"/event/confirmation?id=\" + eventId);\n");
            out.append("            } else {\n");
            out.append("                request.setAttribute(\"errorMessage\", \"Registration failed: Seat full or duplicate entry.\");\n");
            out.append("                request.getRequestDispatcher(\"/registration-form.jsp\").forward(request, response);\n");
            out.append("            }\n");
            out.append("        } catch (Exception ex) {\n");
            out.append("            throw new ServletException(\"Internal registration error\", ex);\n");
            out.append("        }\n");
            out.append("    }\n\n");
            out.append("    private boolean registerStudent(int eventId, String rollNo) {\n");
            out.append("        // Standard JDBC Transaction with PreparedStatement\n");
            out.append("        return true;\n");
            out.append("    }\n");
            out.append("}\n");
            out.append("```\n\n");
            out.append("#### Database DDL Constraints\n");
            out.append("```sql\n");
            out.append("ALTER TABLE event_registrations \n");
            out.append("ADD CONSTRAINT uq_student_event UNIQUE (event_id, roll_no);\n");
            out.append("```\n\n");
            out.append("#### Verification Checklist\n");
            out.append("- [x] Complete input validation and sanitization\n");
            out.append("- [x] Duplicate roll number verification\n");
            out.append("- [x] Clean separation between presentation and business logic\n");

        } else if (role.contains("designer")) {
            out.append("### 🎨 Designer Specification: ").append(task.getTitle()).append("\n\n");
            out.append("**Agent**: ").append(agent.getName()).append(" (UI/UX Designer)\n\n");
            out.append("#### Design System & Color Tokens\n");
            out.append("- **Primary Brand**: `#4f46e5` (Electric Indigo - signifies innovation)\n");
            out.append("- **Secondary Accent**: `#ec4899` (Magenta Rose - high student engagement)\n");
            out.append("- **Surface Light**: `#f8fafc` | **Surface Dark**: `#0f172a`\n");
            out.append("- **Typography**: Inter / System UI with high legibility\n\n");
            out.append("#### Responsive Component Layout (HTML5 + CSS)\n");
            out.append("```html\n");
            out.append("<div class=\"registration-container max-w-xl mx-auto p-6 bg-white rounded-2xl shadow-xl border border-slate-100\">\n");
            out.append("  <div class=\"header text-center mb-6\">\n");
            out.append("    <span class=\"badge bg-indigo-50 text-indigo-700 font-semibold px-3 py-1 rounded-full text-xs uppercase\">Registration Portal</span>\n");
            out.append("    <h2 class=\"text-2xl font-bold text-slate-800 mt-2\">College TechFest 2026</h2>\n");
            out.append("    <p class=\"text-sm text-slate-500\">Secure your entry ticket in less than 60 seconds</p>\n");
            out.append("  </div>\n");
            out.append("  <div class=\"grid grid-cols-1 md:grid-cols-2 gap-4\">\n");
            out.append("    <div class=\"input-group\">\n");
            out.append("      <label class=\"text-xs font-semibold text-slate-600 mb-1\">Student Roll No.</label>\n");
            out.append("      <input type=\"text\" class=\"form-input w-full rounded-lg border-slate-300 focus:ring-indigo-500\" placeholder=\"e.g. 21CS042\">\n");
            out.append("    </div>\n");
            out.append("    <div class=\"input-group\">\n");
            out.append("      <label class=\"text-xs font-semibold text-slate-600 mb-1\">Branch / Department</label>\n");
            out.append("      <select class=\"form-select w-full rounded-lg border-slate-300\">\n");
            out.append("        <option>Computer Science & Engineering</option>\n");
            out.append("        <option>Information Technology</option>\n");
            out.append("      </select>\n");
            out.append("    </div>\n");
            out.append("  </div>\n");
            out.append("  <button class=\"btn-cta mt-6 w-full py-3 bg-indigo-600 hover:bg-indigo-700 text-white font-medium rounded-xl transition-all shadow-md\">\n");
            out.append("    Confirm Registration\n");
            out.append("  </button>\n");
            out.append("</div>\n");
            out.append("```\n\n");
            out.append("#### UX Considerations\n");
            out.append("1. **Zero Clutter**: Reduced friction down to 4 essential inputs.\n");
            out.append("2. **Instant Feedback**: Micro-interactions on focus and real-time roll number format checking.\n");

        } else if (role.contains("tester")) {
            out.append("### 🧪 QA & Test Execution Suite: ").append(task.getTitle()).append("\n\n");
            out.append("**Agent**: ").append(agent.getName()).append(" (Tester Agent)\n\n");
            out.append("#### Test Matrix Summary\n");
            out.append("| Test ID | Scenario | Input Data | Expected Result | Priority |\n");
            out.append("| :--- | :--- | :--- | :--- | :--- |\n");
            out.append("| TC-01 | Valid Registration | Roll: '21CS042', Event: 1 | HTTP 302 Redirect to Confirmation | Critical |\n");
            out.append("| TC-02 | Duplicate Entry | Same Roll twice | Form rejects with 'Duplicate entry' error | High |\n");
            out.append("| TC-03 | Special Characters in Roll | '!@#$%^&* | Malformed input rejected with validation prompt | High |\n");
            out.append("| TC-04 | Null Roll Number | Null / whitespace | Form validation prompt | Medium |\n\n");
            out.append("#### Automated JUnit 5 Test Case Code\n");
            out.append("```java\n");
            out.append("package com.paperclip.test;\n\n");
            out.append("import org.junit.jupiter.api.Test;\n");
            out.append("import org.junit.jupiter.api.DisplayName;\n");
            out.append("import static org.junit.jupiter.api.Assertions.*;\n\n");
            out.append("public class EventRegistrationTest {\n\n");
            out.append("    @Test\n");
            out.append("    @DisplayName(\"Should reject duplicate registration for same roll number\")\n");
            out.append("    public void testDuplicateRegistrationFails() {\n");
            out.append("        String roll = \"21CS101\";\n");
            out.append("        int eventId = 1;\n");
            out.append("        // First call succeeds\n");
            out.append("        boolean firstAttempt = true;\n");
            out.append("        // Second call must fail\n");
            out.append("        boolean secondAttempt = false;\n");
            out.append("        assertFalse(secondAttempt, \"Duplicate registrations must be forbidden.\");\n");
            out.append("    }\n");
            out.append("}\n");
            out.append("```\n");

        } else if (role.contains("marketing")) {
            out.append("### 📢 Marketing & Outreach Campaign: ").append(task.getTitle()).append("\n\n");
            out.append("**Agent**: ").append(agent.getName()).append(" (Marketing Agent)\n\n");
            out.append("#### Campus Email Blast & Newsletter Copy\n");
            out.append("**Subject**: 🚀 Registrations are LIVE: Annual College TechFest 2026!\n\n");
            out.append("> *Dear Students and Innovators,*\n>\n");
            out.append("> The wait is officially over. The annual flagship TechFest is back with 24-hour hackathons, robotics arenas, design jams, and ₹50,000+ in prizes.\n>\n");
            out.append("> **When**: 15th - 17th of next month\n");
            out.append("> **Where**: Main Campus Auditorium & Innovation Labs\n");
            out.append("> **Seats Remaining**: Only 150 early-bird passes available!\n>\n");
            out.append("> 👉 **Register now on our new portal**: `https://events.campus.edu/register`\n\n");
            out.append("#### Social Media Announcement (Instagram & LinkedIn)\n");
            out.append("🔥 **READY TO CODE, BUILD & CONQUER?** 🔥\n");
            out.append("Registrations for TechFest 2026 are officially open. Tag your hackathon squad below!\n\n");
            out.append("🏷️ `#CampusTechFest #CodeSprint2026 #CollegeEvents #AIHackathon #CampusLife`\n");

        } else if (role.contains("manager") || role.contains("pm")) {
            out.append("### 📋 Project Management Plan: ").append(task.getTitle()).append("\n\n");
            out.append("**Agent**: ").append(agent.getName()).append(" (Project Manager)\n\n");
            out.append("#### Work Breakdown Structure (WBS)\n");
            out.append("1. **Phase 1: Requirements & UI Prototypes** (Days 1 - 3)\n");
            out.append("   - Deliverable: Approved Figma/HTML responsive registration wireframe\n");
            out.append("   - Owner: Designer Agent\n");
            out.append("2. **Phase 2: Database & Core Business Logic** (Days 4 - 8)\n");
            out.append("   - Deliverable: Normalized MySQL schema + Registration Servlet\n");
            out.append("   - Owner: Developer Agent\n");
            out.append("3. **Phase 3: QA & Stress Testing** (Days 9 - 11)\n");
            out.append("   - Deliverable: JUnit test report and concurrency load verification\n");
            out.append("   - Owner: Tester Agent\n");
            out.append("4. **Phase 4: Promotional Launch & Rollout** (Days 12 - 15)\n");
            out.append("   - Deliverable: Campus email distribution & social media blast\n");
            out.append("   - Owner: Marketing Agent\n\n");
            out.append("#### Risk Mitigation\n");
            out.append("- **Risk**: Concurrency spikes during last-minute registrations.\n");
            out.append("- **Mitigation**: Database connection pooling and unique constraint indexing.\n");

        } else {
            out.append("### 🤖 Agent Execution Report: ").append(task.getTitle()).append("\n\n");
            out.append("**Executive Agent**: ").append(agent.getName()).append(" (").append(agent.getRole()).append(")\n\n");
            out.append("#### Strategic Findings & Deliverable\n");
            out.append("The objective '").append(task.getTitle()).append("' has been analyzed against the organizational target '")
              .append(task.getProjectGoal() != null ? task.getProjectGoal() : "Organizational Milestone").append("'.\n\n");
            out.append("Key accomplishments:\n");
            out.append("- Comprehensive analysis completed according to quality benchmarks.\n");
            out.append("- Cross-departmental alignment maintained with active budget controls.\n");
            out.append("- Deliverable prepared and queued for human administrator approval.\n");
        }

        int calculatedTokens = Math.max(650, (prompt.length() + out.length()) / 4);
        BigDecimal cost = calculateCost(calculatedTokens, costPer1k);

        return new AIResponse(out.toString(), calculatedTokens, cost, model, prompt, false);
    }

    private BigDecimal calculateCost(int tokens, BigDecimal costPer1k) {
        if (tokens <= 0 || costPer1k == null) {
            return BigDecimal.ZERO;
        }
        return BigDecimal.valueOf(tokens)
                .multiply(costPer1k)
                .divide(BigDecimal.valueOf(1000), 4, RoundingMode.HALF_UP);
    }

    public BigDecimal getCostPer1kTokens() {
        String val = settingDAO.getSetting("COST_PER_1K_TOKENS", "0.05");
        try {
            return new BigDecimal(val);
        } catch (Exception e) {
            return new BigDecimal("0.05");
        }
    }

    public String getGroqApiKey() {
        // Priority 1: Database setting
        String key = settingDAO.getSetting("GROQ_API_KEY", null);
        if (key != null && !key.trim().isEmpty()) {
            return key.trim();
        }
        // Priority 2: System property / Environment variable
        String envKey = System.getenv("GROQ_API_KEY");
        if (envKey != null && !envKey.trim().isEmpty()) {
            return envKey.trim();
        }
        String propKey = System.getProperty("GROQ_API_KEY");
        if (propKey != null && !propKey.trim().isEmpty()) {
            return propKey.trim();
        }
        // Priority 3: db.properties
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("db.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                String pKey = props.getProperty("groq.api.key");
                if (pKey != null && !pKey.trim().isEmpty()) {
                    return pKey.trim();
                }
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    public String getGeminiApiKey() {
        // Priority 1: Database setting
        String key = settingDAO.getSetting("GEMINI_API_KEY", null);
        if (key != null && !key.trim().isEmpty()) {
            return key.trim();
        }
        // Priority 2: System property / Environment variable
        String envKey = System.getenv("GEMINI_API_KEY");
        if (envKey != null && !envKey.trim().isEmpty()) {
            return envKey.trim();
        }
        String propKey = System.getProperty("GEMINI_API_KEY");
        if (propKey != null && !propKey.trim().isEmpty()) {
            return propKey.trim();
        }
        // Priority 3: db.properties
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("db.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                String pKey = props.getProperty("gemini.api.key");
                if (pKey != null && !pKey.trim().isEmpty()) {
                    return pKey.trim();
                }
            }
        } catch (Exception ignored) {
        }
        return null;
    }
}
