# 📎 AI Agent Organization & Task Orchestration System

> **A comprehensive college-level web application inspired by Paperclip, demonstrating AI Virtual Agent Organization, Work Breakdown, Asynchronous Execution via AJAX & XML, Supabase (PostgreSQL) Cloud Database, Budget Guardrails, Human-in-the-Loop Governance, and Dual Deployment (Apache Tomcat 10.1 & Vercel).**

---

## 🌟 Overview & Core Idea

In modern agentic computing, autonomous agents collaborate within an organizational structure to accomplish complex goals. **PaperClip Orchestrator** models a virtual organization of specialized AI personas (CEO, Project Manager, Developer, Designer, Tester, Marketing).

The system allows an administrator to:
1. **Define High-Level Strategic Goals & Initiatives**: Specify measurable objectives and project milestones.
2. **Break Goals Down into Tasks**: Allocate work items with priority weighting (Urgent, High, Medium, Low).
3. **Organize Virtual AI Hierarchy**: Model hierarchical reporting structures (CEO &rarr; Managers &rarr; Engineers &rarr; QA &rarr; Specialists).
4. **Execute AI Agents via AJAX & XML**: Trigger asynchronous executions via `XMLHttpRequest` receiving XML data streams.
5. **Enforce Hard Budget Guardrails**: Track token expenditures in Indian Rupees (₹) and automatically halt agents that exceed their monthly budget.
6. **Subject All Deliverables to Human Review**: Prevent AI outputs from entering production without human administrative sign-off (Approve or Reject with feedback comments).
7. **Exchange Data via XML & Java DOM Parser**: Ingest and export task definitions using standard XML and `DocumentBuilderFactory`.
8. **Deploy Anywhere**: Runs natively on **Apache Tomcat 10.1** (Jakarta Servlets, JSP, JDBC) and **Vercel** (Serverless Node.js + Static Modern Frontend) powered by a single **Supabase (PostgreSQL 14+)** cloud database.

---

## 🏗️ Technology Stack & Dual Architecture

| Layer | Apache Tomcat 10.1 Stack | Vercel Serverless Stack |
| :--- | :--- | :--- |
| **Backend Runtime** | Java 17 / 21 (Jakarta EE 10) | Node.js 18+ Serverless Functions |
| **Web Server / Host** | Apache Tomcat 10.1 | Vercel Edge / Serverless Cloud |
| **Architecture** | Classic MVC (Model-View-Controller) | Micro-APIs (`/api/*`) + SPA Client |
| **Database** | **Supabase (PostgreSQL 14+)** via JDBC | **Supabase (PostgreSQL 14+)** via `pg` Pool |
| **Presentation Layer** | JSP + JSTL 3.0 (`/WEB-INF/views/`) | Semantic HTML5, CSS3, Vanilla JS (`/public/`) |
| **Asynchronous Engine**| Native AJAX (`XMLHttpRequest`) | Native AJAX (`XMLHttpRequest`) |
| **Data Interchange** | XML Feeds + Java DOM Parser | XML Feeds + Browser `DOMParser` |
| **AI Integration** | Google Gemini REST API + Fallback | Google Gemini REST API + Fallback |
| **Auth & Security** | `HttpSession` + "Remember Me" Cookies | Token/Session state + Cookie preferences |

---

## 🚀 Key Features

### 1. Dual Deployment Architecture (Tomcat + Vercel)
- **Apache Tomcat 10.1**: Built using standard Maven (`war` package), deploying servlets, filters, and JSPs under `/paperclip`.
- **Vercel Cloud**: Serverless functions in `/api/` and static HTML/CSS/JS in `/public/`, fully deployable with a single command or GitHub push.
- **Shared Cloud Database**: Both environments connect to the same **Supabase PostgreSQL** instance, synchronizing data instantly across local and cloud environments.

### 2. AJAX & XML Implementation
- **Classical Asynchronous JavaScript (`XMLHttpRequest`)**: Non-blocking client-server communication without page reloads.
- **Live RESTful XML Telemetry Feeds**:
  - `/api/xml/agents`: Hierarchical XML breakdown of agents, budget utilization, and KPI metrics.
  - `/api/xml/tasks`: Task telemetry feed in valid XML format.
- **Asynchronous AI Agent Runner with XML Payloads (`/api/ajax/run-agent`)**:
  - Dispatches execution in the background via AJAX.
  - Returns execution statistics and generated markdown inside `<content><![CDATA[ ... ]]></content>` blocks.
- **XML DOM Parser (Task Importer)**:
  - Java server-side parser using `javax.xml.parsers.DocumentBuilderFactory` and `Transformer`.
  - Client-side parser using the browser's native `DOMParser` API.
  - Dedicated **AJAX & XML Hub** (`/xml-center` on Tomcat, `/xml-center.html` on Vercel) with raw XML syntax inspector.

### 3. Virtual Organization & Hierarchy (Paperclip Model)
- Visual organizational tree showing top-level leadership (CEO), department managers, and individual contributors.
- Each agent has a configured role, system prompt persona, avatar badge color, AI model, and monthly budget cap.

### 4. Strategic Projects & Milestone Tracking
- Group tasks under strategic organizational initiatives (preloaded demo: *"Online College Event Registration System"*).
- Visual progress meters displaying the percentage of approved tasks completed.

### 5. Multi-Agent Task Board & Prioritization
- Priority indicators: `URGENT`, `HIGH`, `MEDIUM`, `LOW`.
- State transitions: `PENDING` &rarr; `ASSIGNED` &rarr; `IN_PROGRESS` &rarr; `AWAITING_APPROVAL` &rarr; `COMPLETED` / `REJECTED`.

### 6. AI Agent Execution (Google Gemini API & Resilient Simulator)
- Calls Google Gemini 1.5 Flash / Pro API with custom persona prompts and task instructions.
- Includes a resilient offline role-based AI simulator that generates contextual deliverables even if no API key is provided, ensuring flawless offline college evaluations.

### 7. Human-in-the-Loop Governance
- Safety policy: AI outputs **never** transition to completed automatically.
- Dedicated review queue where administrators inspect submitted solutions, write feedback notes, and approve or reject deliverables.

### 8. Budget Guardrails & Cost Telemetry
- Cost tracking based on tokens used (configurable rate in INR: ₹0.05 per 1,000 tokens).
- Hard budget caps: When an agent hits their monthly threshold, further executions are immediately blocked with a warning.
- Single-click budget reset sandbox for demonstrations.

### 9. Comprehensive Audit Telemetry
- All actions (agent creation, task creation, executions, reviews, budget blocks) recorded in `agent_activity` with timestamps, costs, and statuses.

### 10. Sessions, Cookies & Dark/Light Mode
- HTTP Session authentication protecting all administrative routes.
- "Remember Me" persistent cookie for auto-login.
- Persistent UI Theme toggle (Obsidian Dark vs. Modern Light) synced across browser sessions via cookies.

---

## 💻 Running Locally on Apache Tomcat 10.1

### Prerequisites
- JDK 17 or higher
- Apache Maven 3.9+
- Apache Tomcat 10.1
- Local PostgreSQL 14+ or remote Supabase credentials

### Configuration
Edit `src/main/resources/db.properties` (or set environment variable `SUPABASE_DB_URL`):
```properties
db.url=jdbc:postgresql://localhost:5432/ai_orchestrator_db
db.username=postgres
db.password=root
db.driver=org.postgresql.Driver
```

### Build & Deploy
```bash
# 1. Package the WAR file
mvn clean package

# 2. Copy WAR to Tomcat webapps folder
copy target\paperclip.war "C:\Program Files\Apache Software Foundation\Tomcat 10.1\webapps\"

# 3. Start Tomcat
& "C:\Program Files\Apache Software Foundation\Tomcat 10.1\bin\catalina.bat" run
```

Access the application at: **`http://localhost:8080/paperclip`**

---

### Quick Deployment via Vercel CLI:
```bash
# Install dependencies
npm install

# Deploy to Vercel
npx vercel

# Set your Supabase Environment Variables
npx vercel env add DATABASE_URL
npx vercel env add SUPABASE_DB_URL
npx vercel env add SUPABASE_URL
npx vercel env add SUPABASE_ANON_KEY

# Deploy to production
npx vercel --prod
```

---

## 📡 AJAX & XML Architecture Details

```
+-------------------------------------------------------------------------------+
|                             CLIENT BROWSER                                    |
|                                                                               |
|   +---------------------+   XMLHttpRequest()   +--------------------------+   |
|   |   JavaScript DOM    | -------------------> |    Async XML Telemetry   |   |
|   |  xhr.responseXML    | <------------------- |  /api/xml/agents         |   |
|   |  DOMParser() API    |    (XML Payload)     |  /api/xml/tasks          |   |
|   +---------------------+                      +--------------------------+   |
+-------------------------------------------------------------------------------+
                                         |
                                         v
+-------------------------------------------------------------------------------+
|                       BACKEND ENGINE (Tomcat or Vercel)                       |
|                                                                               |
|   +------------------------------------+  +-------------------------------+   |
|   |   Java DocumentBuilderFactory      |  |  Asynchronous Agent Runner    |   |
|   |   org.w3c.dom.Document / Elements  |  |  /api/ajax/run-agent          |   |
|   |   javax.xml.transform.Transformer  |  |  (Streams XML with CDATA)     |   |
|   +------------------------------------+  +-------------------------------+   |
+-------------------------------------------------------------------------------+
                                         |
                                         v
+-------------------------------------------------------------------------------+
|                       SUPABASE CLOUD DATABASE (PostgreSQL)                    |
|   agents | tasks | task_results | approvals | activity_logs | settings        |
+-------------------------------------------------------------------------------+
```

## 👥 Default Credentials

- **URL (Tomcat):** `http://localhost:8080/paperclip`
- **URL (Vercel):** `https://[your-project].vercel.app`
- **Email:** `admin@paperclip.ai`
- **Password:** `Admin@123`
