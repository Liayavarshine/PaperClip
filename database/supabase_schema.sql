-- ====================================================================
-- AI Agent Organization & Task Orchestration System
-- Supabase / PostgreSQL Schema & Demonstration Seed Data
-- Compatible with Supabase Cloud & PostgreSQL 14+
-- ====================================================================

-- 1. Clean existing tables if present
DROP TABLE IF EXISTS approvals CASCADE;
DROP TABLE IF EXISTS task_results CASCADE;
DROP TABLE IF EXISTS agent_activity CASCADE;
DROP TABLE IF EXISTS tasks CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS agents CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS system_settings CASCADE;

-- --------------------------------------------------------------------
-- 1. Users Table (Authentication & Role Management)
-- --------------------------------------------------------------------
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    role VARCHAR(20) NOT NULL DEFAULT 'ADMIN',
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- --------------------------------------------------------------------
-- 2. Agents Table (Virtual AI Organization Hierarchy)
-- --------------------------------------------------------------------
CREATE TABLE agents (
    agent_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    role VARCHAR(50) NOT NULL,
    description TEXT,
    ai_provider VARCHAR(50) NOT NULL DEFAULT 'Google Gemini',
    ai_model VARCHAR(50) NOT NULL DEFAULT 'gemini-1.5-flash',
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE')),
    monthly_budget NUMERIC(10,2) NOT NULL DEFAULT 100.00,
    used_budget NUMERIC(10,2) NOT NULL DEFAULT 0.00,
    parent_agent_id INT NULL REFERENCES agents(agent_id) ON DELETE SET NULL,
    system_prompt TEXT,
    avatar_color VARCHAR(20) DEFAULT '#4f46e5',
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- --------------------------------------------------------------------
-- 3. Projects Table (Goals and Initiatives)
-- --------------------------------------------------------------------
CREATE TABLE projects (
    project_id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    goal TEXT NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'IN_PROGRESS' CHECK (status IN ('PLANNING', 'IN_PROGRESS', 'COMPLETED', 'ON_HOLD')),
    start_date DATE NULL,
    target_date DATE NULL,
    user_id INT NULL REFERENCES users(user_id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- --------------------------------------------------------------------
-- 4. Tasks Table (Units of Work assigned to Agents)
-- --------------------------------------------------------------------
CREATE TABLE tasks (
    task_id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    project_id INT NOT NULL REFERENCES projects(project_id) ON DELETE CASCADE,
    assigned_agent_id INT NULL REFERENCES agents(agent_id) ON DELETE SET NULL,
    user_id INT NULL REFERENCES users(user_id) ON DELETE SET NULL,
    priority VARCHAR(20) NOT NULL DEFAULT 'MEDIUM' CHECK (priority IN ('LOW', 'MEDIUM', 'HIGH', 'URGENT')),
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'ASSIGNED', 'IN_PROGRESS', 'AWAITING_APPROVAL', 'COMPLETED', 'REJECTED')),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ NULL
);

-- --------------------------------------------------------------------
-- 5. Task Results Table (AI Outputs & Token Cost Tracking)
-- --------------------------------------------------------------------
CREATE TABLE task_results (
    result_id SERIAL PRIMARY KEY,
    task_id INT NOT NULL REFERENCES tasks(task_id) ON DELETE CASCADE,
    agent_id INT NOT NULL REFERENCES agents(agent_id) ON DELETE CASCADE,
    prompt_sent TEXT,
    result_content TEXT NOT NULL,
    tokens_used INT NOT NULL DEFAULT 0,
    execution_cost NUMERIC(10,4) NOT NULL DEFAULT 0.0000,
    ai_model_used VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- --------------------------------------------------------------------
-- 6. Approvals Table (Human-in-the-Loop Review Governance)
-- --------------------------------------------------------------------
CREATE TABLE approvals (
    approval_id SERIAL PRIMARY KEY,
    task_id INT NOT NULL REFERENCES tasks(task_id) ON DELETE CASCADE,
    result_id INT NULL REFERENCES task_results(result_id) ON DELETE SET NULL,
    reviewed_by INT NULL REFERENCES users(user_id) ON DELETE SET NULL,
    action VARCHAR(20) NOT NULL CHECK (action IN ('APPROVED', 'REJECTED')),
    feedback_comments TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- --------------------------------------------------------------------
-- 7. Agent Activity Table (Audit Logs & Telemetry)
-- --------------------------------------------------------------------
CREATE TABLE agent_activity (
    activity_id SERIAL PRIMARY KEY,
    agent_id INT NULL REFERENCES agents(agent_id) ON DELETE SET NULL,
    task_id INT NULL REFERENCES tasks(task_id) ON DELETE SET NULL,
    action VARCHAR(100) NOT NULL,
    status VARCHAR(50) NOT NULL,
    details TEXT,
    cost NUMERIC(10,4) NOT NULL DEFAULT 0.0000,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- --------------------------------------------------------------------
-- 8. System Settings Table (Configuration & API Keys)
-- --------------------------------------------------------------------
CREATE TABLE system_settings (
    setting_key VARCHAR(50) PRIMARY KEY,
    setting_value TEXT NOT NULL,
    description VARCHAR(255)
);

-- --------------------------------------------------------------------
-- INITIAL DEMONSTRATION SEED DATA
-- --------------------------------------------------------------------

-- 1. Default Admin User: admin / admin123
INSERT INTO users (username, password, full_name, email, role) VALUES 
('admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'System Administrator', 'admin@ai-orchestrator.edu', 'ADMIN');

-- 2. System Settings
INSERT INTO system_settings (setting_key, setting_value, description) VALUES
('GEMINI_API_KEY', '', 'Google Gemini API Key for real-time AI Agent execution'),
('COST_PER_1K_TOKENS', '0.05', 'Cost in INR (₹) per 1,000 tokens'),
('ORGANIZATION_NAME', 'AI Startup (CampusHub Innovations)', 'Virtual Organization Name'),
('DEFAULT_CURRENCY', '₹', 'Currency Symbol for Display');

-- 3. Virtual Organization Agents (Hierarchy: CEO -> PM -> Dev, Designer, Tester, Marketing)
INSERT INTO agents (agent_id, name, role, description, ai_provider, ai_model, status, monthly_budget, used_budget, parent_agent_id, system_prompt, avatar_color) VALUES 
(1, 'Alex Rivera (CEO)', 'CEO Agent', 'Executive strategic agent overseeing overall organization goals, budget allocation, and inter-team alignment.', 'Google Gemini', 'gemini-1.5-flash', 'ACTIVE', 500.00, 12.50, NULL, 
 'You are the Chief Executive Officer (CEO) AI Agent. You focus on strategic goals, project viability, architectural vision, and high-level milestones.', '#0f172a');

INSERT INTO agents (agent_id, name, role, description, ai_provider, ai_model, status, monthly_budget, used_budget, parent_agent_id, system_prompt, avatar_color) VALUES 
(2, 'Marcus Vance (PM)', 'Project Manager', 'Agile project manager directing sprints, work breakdowns, task assignments, and delivery tracking.', 'Google Gemini', 'gemini-1.5-flash', 'ACTIVE', 250.00, 32.00, 1, 
 'You are a Senior Technical Project Manager AI Agent. You excel at breaking complex goals into structured implementation phases, sprint deliverables, and acceptance criteria.', '#2563eb');

INSERT INTO agents (agent_id, name, role, description, ai_provider, ai_model, status, monthly_budget, used_budget, parent_agent_id, system_prompt, avatar_color) VALUES 
(3, 'Devon Code (Dev)', 'Developer Agent', 'Full-stack software engineer responsible for writing clean Java, SQL schemas, Servlets, and business logic.', 'Google Gemini', 'gemini-1.5-flash', 'ACTIVE', 150.00, 35.00, 2, 
 'You are an Expert Full-Stack Java Software Engineer AI Agent. You deliver modular, production-ready, well-documented Java code, SQL schemas, and MVC architecture implementations.', '#10b981');

INSERT INTO agents (agent_id, name, role, description, ai_provider, ai_model, status, monthly_budget, used_budget, parent_agent_id, system_prompt, avatar_color) VALUES 
(4, 'Sophia Canvas (UI)', 'Designer Agent', 'UI/UX specialist crafting user interfaces, wireframes, modern CSS styling, and responsive user flows.', 'Google Gemini', 'gemini-1.5-flash', 'ACTIVE', 120.00, 20.00, 2, 
 'You are a Senior UI/UX Designer AI Agent. You craft clean, accessible, modern web interfaces with HTML5, CSS3, modern typography, responsive grids, and delightful interactions.', '#ec4899');

INSERT INTO agents (agent_id, name, role, description, ai_provider, ai_model, status, monthly_budget, used_budget, parent_agent_id, system_prompt, avatar_color) VALUES 
(5, 'Tessa Shield (QA)', 'Tester Agent', 'Quality assurance specialist generating unit tests, validation rules, edge cases, and automated test suites.', 'Google Gemini', 'gemini-1.5-flash', 'ACTIVE', 100.00, 15.00, 2, 
 'You are a Lead QA and Automation Test Engineer AI Agent. You write thorough JUnit test suites, edge case scenarios, boundary value tests, and validation matrices.', '#f59e0b');

INSERT INTO agents (agent_id, name, role, description, ai_provider, ai_model, status, monthly_budget, used_budget, parent_agent_id, system_prompt, avatar_color) VALUES 
(6, 'Maya Reach (Growth)', 'Marketing Agent', 'Growth and communication specialist creating promotional copy, student outreach campaigns, and event launches.', 'Google Gemini', 'gemini-1.5-flash', 'ACTIVE', 100.00, 10.00, 2, 
 'You are a Digital Marketing and Growth Strategy AI Agent. You craft compelling promotional copy, email campaigns, social media announcements, and event launch plans.', '#8b5cf6');

-- Reset identity sequence for agents
SELECT setval('agents_agent_id_seq', (SELECT MAX(agent_id) FROM agents));

-- 4. Demonstration Project / Goal
INSERT INTO projects (project_id, name, goal, description, status, start_date, target_date) VALUES 
(1, 'Online College Event Registration System', 
    'Build an Online College Event Registration System featuring event discovery, student registrations, ticketing, automated email confirmations, and administrative attendance tracking.',
    'A centralized web portal empowering college clubs and departments to host technical, cultural, and sports events with online student registrations and live seat availability.',
    'IN_PROGRESS', CURRENT_DATE - INTERVAL '5 days', CURRENT_DATE + INTERVAL '25 days');

SELECT setval('projects_project_id_seq', (SELECT MAX(project_id) FROM projects));

-- 5. Demonstration Tasks
INSERT INTO tasks (task_id, title, description, project_id, assigned_agent_id, priority, status, created_at) VALUES 
(1, 'Design registration page', 
 'Create a responsive, modern HTML5 & CSS3 registration form for college events including Student Name, College Roll No, Department, Event Category, and Payment/Pass selection.', 
 1, 4, 'HIGH', 'AWAITING_APPROVAL', CURRENT_TIMESTAMP - INTERVAL '2 days');

INSERT INTO tasks (task_id, title, description, project_id, assigned_agent_id, priority, status, created_at, completed_at) VALUES 
(2, 'Create database schema', 
 'Design normalized MySQL / PostgreSQL relational database schema for events, attendees, ticket categories, and payment transactions with foreign key constraints.', 
 1, 3, 'URGENT', 'COMPLETED', CURRENT_TIMESTAMP - INTERVAL '4 days', CURRENT_TIMESTAMP - INTERVAL '1 day');

INSERT INTO tasks (task_id, title, description, project_id, assigned_agent_id, priority, status, created_at) VALUES 
(3, 'Develop registration module', 
 'Develop a Java Servlet and JDBC DAO module to process event registration requests, validate duplicate roll numbers, and record attendee details securely.', 
 1, 3, 'HIGH', 'ASSIGNED', CURRENT_TIMESTAMP - INTERVAL '1 day');

INSERT INTO tasks (task_id, title, description, project_id, assigned_agent_id, priority, status, created_at) VALUES 
(4, 'Test registration module', 
 'Formulate JUnit test cases and boundary validation scenarios covering invalid roll numbers, duplicate submissions, and SQL injection prevention.', 
 1, 5, 'MEDIUM', 'PENDING', CURRENT_TIMESTAMP - INTERVAL '1 day');

INSERT INTO tasks (task_id, title, description, project_id, assigned_agent_id, priority, status, created_at) VALUES 
(5, 'Create promotional content', 
 'Draft an enthusiastic campus-wide launch newsletter, social media announcements (Instagram & LinkedIn), and poster copy for the annual Hackathon and TechFest registration launch.', 
 1, 6, 'MEDIUM', 'PENDING', CURRENT_TIMESTAMP - INTERVAL '1 day');

SELECT setval('tasks_task_id_seq', (SELECT MAX(task_id) FROM tasks));

-- 6. Task Results for Pre-loaded Data
INSERT INTO task_results (result_id, task_id, agent_id, prompt_sent, result_content, tokens_used, execution_cost, ai_model_used, created_at) VALUES 
(1, 1, 4, 
 'Role: Designer Agent\nTask: Design registration page\nDescription: Create responsive HTML/CSS registration form for college events...',
 '### 🎨 UI/UX Solution: Modern College Event Registration Portal\n\nHere is the responsive, accessible registration layout designed with modern card styling, gradient accents, and form validation indicators:\n\n```html\n<div class="event-registration-card shadow-lg p-4 rounded-4 bg-white">\n  <div class="text-center mb-4">\n    <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill mb-2">Annual TechFest 2026</span>\n    <h2 class="fw-bold text-dark">Event Registration</h2>\n    <p class="text-muted">Reserve your seat for workshops, hackathons & technical talks</p>\n  </div>\n  <form id="eventRegForm" class="needs-validation" novalidate>\n    <div class="row g-3">\n      <div class="col-md-6">\n        <label class="form-label fw-semibold">Full Name</label>\n        <input type="text" class="form-control" placeholder="e.g. Rahul Sharma" required>\n      </div>\n      <div class="col-md-6">\n        <label class="form-label fw-semibold">University Roll No.</label>\n        <input type="text" class="form-control" placeholder="e.g. 21CS042" required>\n      </div>\n      <div class="col-md-6">\n        <label class="form-label fw-semibold">Department</label>\n        <select class="form-select" required>\n          <option value="">Select Branch...</option>\n          <option>Computer Science & Engineering</option>\n          <option>Information Technology</option>\n          <option>Electronics & Communication</option>\n          <option>Mechanical Engineering</option>\n        </select>\n      </div>\n      <div class="col-md-6">\n        <label class="form-label fw-semibold">Track / Event</label>\n        <select class="form-select" required>\n          <option>24-Hour CodeSprint Hackathon</option>\n          <option>AI & Robotics Workshop</option>\n          <option>UI/UX Design Jam</option>\n        </select>\n      </div>\n      <div class="col-12 mt-4">\n        <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold shadow-sm">\n          Complete Registration →\n        </button>\n      </div>\n    </div>\n  </form>\n</div>\n```\n\n#### Key Design Features:\n1. **Mobile-First Responsive Grid**: Adapts cleanly from smartphone screens to 4K displays.\n2. **Accessible Form Controls**: Standardized labels, aria attributes, and clear visual hierarchy.\n3. **Brand Accent Palette**: Uses modern indigo/violet gradient tones for an energetic collegiate feel.',
 820, 2.0500, 'gemini-1.5-flash', CURRENT_TIMESTAMP - INTERVAL '2 days');

INSERT INTO task_results (result_id, task_id, agent_id, prompt_sent, result_content, tokens_used, execution_cost, ai_model_used, created_at) VALUES 
(2, 2, 3, 
 'Role: Developer Agent\nTask: Create database schema\nDescription: Design normalized relational database schema for events...',
 '### 💻 Database Schema Design: College Event System (Supabase / PostgreSQL)\n\n```sql\n-- Events Catalog\nCREATE TABLE events (\n    event_id SERIAL PRIMARY KEY,\n    title VARCHAR(150) NOT NULL,\n    category VARCHAR(50) NOT NULL,\n    event_date TIMESTAMPTZ NOT NULL,\n    venue VARCHAR(100) NOT NULL,\n    max_seats INT NOT NULL DEFAULT 100,\n    registered_count INT NOT NULL DEFAULT 0\n);\n\n-- Attendee Registrations\nCREATE TABLE event_registrations (\n    reg_id SERIAL PRIMARY KEY,\n    event_id INT NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,\n    student_name VARCHAR(100) NOT NULL,\n    roll_no VARCHAR(30) NOT NULL,\n    department VARCHAR(50) NOT NULL,\n    email VARCHAR(100) NOT NULL,\n    registered_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,\n    status VARCHAR(20) DEFAULT ''CONFIRMED'',\n    CONSTRAINT uq_event_student UNIQUE (event_id, roll_no)\n);\n```\n\n**Schema Characteristics:**\n- `uq_event_student` unique compound key guarantees no student can accidentally double-register for the same event.\n- High-performance indexes on `roll_no` and `event_id`.',
 950, 2.3750, 'gemini-1.5-flash', CURRENT_TIMESTAMP - INTERVAL '3 days');

SELECT setval('task_results_result_id_seq', (SELECT MAX(result_id) FROM task_results));

-- 7. Approvals History
INSERT INTO approvals (approval_id, task_id, result_id, reviewed_by, action, feedback_comments, created_at) VALUES 
(1, 2, 2, 1, 'APPROVED', 'Relational constraints and unique index on (event_id, roll_no) look robust. Ready for production implementation in Supabase.', CURRENT_TIMESTAMP - INTERVAL '1 day');

SELECT setval('approvals_approval_id_seq', (SELECT MAX(approval_id) FROM approvals));

-- 8. Initial Activity Logs
INSERT INTO agent_activity (agent_id, task_id, action, status, details, cost, created_at) VALUES 
(3, 2, 'AI Task Executed', 'Success', 'Developer Agent generated normalized Supabase/PostgreSQL schema for Event Registration.', 2.3750, CURRENT_TIMESTAMP - INTERVAL '3 days'),
(3, 2, 'Human Review', 'Approved', 'Task approved by Administrator: Schema approved for production.', 0.0000, CURRENT_TIMESTAMP - INTERVAL '1 day'),
(4, 1, 'AI Task Executed', 'Success', 'Designer Agent generated responsive HTML5/CSS3 registration form mockup.', 2.0500, CURRENT_TIMESTAMP - INTERVAL '2 days'),
(2, NULL, 'Sprint Plan Created', 'Success', 'Marcus Vance (PM) broken down 5 initial deliverables for College Event System.', 1.2000, CURRENT_TIMESTAMP - INTERVAL '5 days');

SELECT setval('agent_activity_activity_id_seq', (SELECT MAX(activity_id) FROM agent_activity));
