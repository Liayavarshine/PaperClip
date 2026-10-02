# 🚀 Vercel & Supabase Cloud Deployment Guide

This guide details how to deploy the **AI Agent Organization & Task Orchestration System (Paperclip)** to **Vercel** with a cloud **Supabase (PostgreSQL 14+)** database.

> **Dual Architecture Benefit:**
> Both **Apache Tomcat 10.1** (running the Java Servlet/JSP WAR) and **Vercel** (running Node.js Serverless Functions + Modern Frontend with AJAX & XML) can connect to the **exact same Supabase cloud database** simultaneously. This allows you to demo local enterprise Java on Tomcat and share a live public URL on Vercel during your college viva!

---

## 📋 Prerequisites

1. A free account on [Supabase](https://supabase.com/)
2. A free account on [Vercel](https://vercel.com/)
3. (Optional) [Vercel CLI](https://vercel.com/docs/cli) installed (`npm install -g vercel`) or a GitHub repository.

---

## 🗄️ Step 1: Set Up Supabase Cloud Database

1. **Log in to Supabase** and click **New Project**.
2. Give your project a name (e.g. `paperclip-ai`) and set a strong database password (keep this password saved).
3. Choose a region close to your users (e.g., `South Asia (Mumbai)` or `East US`).
4. Once your project is created (approx. 1-2 minutes):
   - Go to the **SQL Editor** tab on the left sidebar.
   - Click **New Query**.
   - Open [`database/supabase_schema.sql`](file:///c:/Users/dell/Desktop/Projects/PaperClip/database/supabase_schema.sql) from this project.
   - Copy the entire SQL content, paste it into the Supabase SQL editor, and click **Run**.
   - Confirm that the tables (`users`, `agents`, `projects`, `tasks`, `task_results`, `approvals`, `agent_activity`, `system_settings`) and initial seed data are successfully created.

5. **Get your Database Connection String:**
   - In Supabase, navigate to **Project Settings** (gear icon) &rarr; **Database**.
   - Under **Connection string**, select **URI**.
   - Choose **Session Pooler** (Port `5432`) or **Transaction Pooler** (Port `6543`).
   - Copy the URI. It looks like:
     ```text
     postgresql://postgres.[PROJECT-REF]:[YOUR-PASSWORD]@aws-0-[REGION].pooler.supabase.com:6543/postgres?sslmode=require
     ```
   - Replace `[YOUR-PASSWORD]` with the actual password you set when creating the database.

6. **Get your API Credentials (for REST / Supabase Client):**
   - In Supabase, navigate to **Project Settings** &rarr; **API**.
   - Copy:
     - **Project URL** (`https://[PROJECT-REF].supabase.co`)
     - **anon / public key** (`eyJh...`)

---

## ⚡ Step 2: Deploy to Vercel

### Method A: Deploy via GitHub (Recommended)

1. Push this repository to your GitHub account:
   ```bash
   git init
   git add .
   git commit -m "Paperclip AI Orchestrator with Supabase and Vercel"
   git remote add origin https://github.com/<your-username>/paperclip-ai.git
   git push -u origin main
   ```
2. Log in to [Vercel](https://vercel.com/) and click **Add New...** &rarr; **Project**.
3. Import your GitHub repository (`paperclip-ai`).
4. In the **Configure Project** screen:
   - **Framework Preset**: Other
   - **Root Directory**: `./` (leave default)
5. Expand the **Environment Variables** section and add the following keys:

| Variable Name | Example / Value | Description |
| :--- | :--- | :--- |
| `DATABASE_URL` | `postgresql://postgres.[REF]:[PASS]@[HOST]:6543/postgres?sslmode=require` | Supabase PostgreSQL URI |
| `SUPABASE_DB_URL` | *(Same as DATABASE_URL)* | Alternate alias used by DAO/DB pool |
| `SUPABASE_URL` | `https://[PROJECT-REF].supabase.co` | Supabase Project REST Endpoint |
| `SUPABASE_ANON_KEY`| `eyJh...` | Supabase Public / Anon API Key |
| `GEMINI_API_KEY` | `AIzaSy...` *(Optional)* | Google Gemini API Key for live AI executions |

6. Click **Deploy**.
7. Vercel will install dependencies, package the serverless functions in `api/`, serve static assets in `public/`, and provide your live production URL (e.g., `https://paperclip-ai.vercel.app`).

---

### Method B: Deploy using Vercel CLI

If you prefer deploying directly from your terminal:

```bash
# 1. Login to Vercel
npx vercel login

# 2. Deploy to preview
npx vercel

# 3. Add Environment Variables
npx vercel env add DATABASE_URL
npx vercel env add SUPABASE_DB_URL
npx vercel env add SUPABASE_URL
npx vercel env add SUPABASE_ANON_KEY
npx vercel env add GEMINI_API_KEY

# 4. Deploy to Production
npx vercel --prod
```

---

## 🧪 Step 3: Verify the Live Deployment

Once deployed, visit your Vercel URL:

1. **Login Page (`/login.html` or `/`)**:
   - Default credentials:
     - **Email:** `admin@paperclip.ai`
     - **Password:** `Admin@123`
2. **Dashboard (`/dashboard.html`)**:
   - Check the KPI metric cards, organization budget gauge, and active initiatives.
   - Click **"Poll XML via AJAX"** on the banner to verify native asynchronous XML telemetry.
3. **AI Agents & Org (`/agents.html`)**:
   - View the reporting tree hierarchy (CEO &rarr; Manager &rarr; Engineers &rarr; QA).
   - Test "Hire AI Agent" or toggle status.
4. **Task Board (`/tasks.html`)**:
   - Click **"Run Agent"** on any task. An asynchronous AJAX request (`XMLHttpRequest`) will execute the agent and stream XML telemetry with execution cost and generated output.
5. **Human Approvals (`/approvals.html`)**:
   - Review generated AI deliverables, input feedback, and click **"Approve & Complete"** or **"Reject"**.
6. **AJAX & XML Hub (`/xml-center.html`)**:
   - Test the live `XMLHttpRequest` poller against `/api/xml/agents` and `/api/xml/tasks`.
   - Inspect raw XML responses with syntax highlighting.
   - Test client-side XML DOM parsing with `<taskImport>`.

---

## 🔄 Step 4: Connecting Local Apache Tomcat to the Same Supabase Database

To have your local Tomcat 10.1 instance query the exact same Supabase database:

1. Open `src/main/resources/db.properties`.
2. Configure your Supabase credentials:
   ```properties
   db.url=jdbc:postgresql://aws-0-[REGION].pooler.supabase.com:6543/postgres?sslmode=require
   db.username=postgres.[PROJECT-REF]
   db.password=[YOUR-SUPABASE-PASSWORD]
   db.driver=org.postgresql.Driver
   ```
   *(Alternatively, set the system environment variable `SUPABASE_DB_URL` or `DATABASE_URL`)*.
3. Rebuild and deploy the WAR:
   ```bash
   mvn clean package
   cp target/paperclip.war "C:\Program Files\Apache Software Foundation\Tomcat 10.1\webapps\"
   ```
4. Access `http://localhost:8080/paperclip`. Any task approved on Tomcat will instantly reflect on Vercel and vice-versa!

---

## 🛠️ Troubleshooting

- **Error: `connection refused` or `timeout`:**
  Ensure you are using the **Pooler** connection string (`pooler.supabase.com`, port `6543` or `5432`) rather than the direct IPv6 connection string if your network does not support IPv6.
- **SSL / Self-Signed Certificate warning:**
  Ensure `?sslmode=require` is appended to the connection string. Both `api/db.js` and Java's `DBConnection.java` enable SSL by default.
- **Vercel Serverless Function Timeout:**
  Vercel Hobby tier allows up to 10 seconds per function call. The resilient AI generator provides simulated output immediately, or Gemini calls resolve within 2-3 seconds.
