# 🏗️ Construction Data Intelligence System

## Overview
**Construction Data Intelligence System** is an enterprise-grade, end-to-end data platform built to transform how construction companies collect, analyze, and act on operational data. The system integrates a **MongoDB** backend, real-time synchronization, interactive **Power BI** dashboards, and a **responsive web application** to deliver a single source of truth for projects, employees, and company performance.

This repository contains the dashboard files, database schema, web application code snippets, and visual previews to demonstrate the platform's capabilities.

---

## Live Preview (Screenshots)
> Visuals below are stored in `dashboard_screenshots/` and `web_app/app_screenshots/` — include these image files in the repository so the previews render on GitHub.

**Home Dashboard (Company KPIs & Overview)**  
![Home Dashboard](dashboard_screenshots/home_dashboard.png)

**Employees Dashboard (Performance & Productivity)**  
![Employees Dashboard](dashboard_screenshots/employees_dashboard.png)

**Projects Dashboard (Progress & Budget Insights)**  
![Projects Dashboard](dashboard_screenshots/projects_dashboard.png)

**Web Application (Interactive Data Management)**  
![Web App UI](web_app/app_screenshots/Web.png)

---

## Key Features & Value
- **Unified data platform:** Seamlessly integrates transactional data and analytical views into a single ecosystem.  
- **Real-time synchronization:** Updates made via the web application are reflected instantly in Power BI dashboards (near real-time), enabling live decision-making.  
- **Interactive dashboards:** Three focused dashboards (Home, Employees, Projects) provide KPI tracking, drill-downs, and trend analysis.  
- **Full CRUD via web app:** Add, update, search, and delete records through an intuitive UI; all changes propagate to analytic views.  
- **Scalable DB design:** ERD and MongoDB schema designed for growth and multi-project deployments.  
- **Operational impact:** Reduces reporting latency, improves visibility across projects, and empowers managers with actionable insights.

---

## Architecture & Data Flow
```
[User / Web App] <--> [API Layer (Flask)] <--> [MongoDB Database]
                                      |
                                      v
                                [Change Stream]
                                      |
                                      v
                               [Power BI / ETL Layer]
                                      |
                                      v
                              [Interactive Dashboards]
```

1. **Web App (Flask)** — serves UI for data entry and management. CRUD actions call the API which updates MongoDB.  
2. **MongoDB** — central operational store. Data modeled for projects, employees, tasks, and time-series metrics.  
3. **Change Stream / Sync** — a change data capture process listens to MongoDB updates (e.g., using MongoDB Change Streams or a small worker) and pushes updates to a staging area or triggers dataset refreshes consumed by Power BI.  
4. **Power BI** — connects to MongoDB (direct query, exported datasets, or intermediate DB/CSV) and visualizes KPIs in three dashboards.

---

## Project Structure (recommended)
```
Construction-Data-Intelligence-System/
│
├── README.md
├── dashboard_screenshots/
│   ├── home_dashboard.png
│   ├── employees_dashboard.png
│   └── projects_dashboard.png
│
├── database/
│   ├── ERD_Diagram.png
│   └── mongodb_schema.json
│
├── web_app/
│   ├── app_screenshots/
│   │   └── web.png
│   └── src/
│       ├── app.py
│       ├── requirements.txt
│       └── templates/ (html files)
│
├── PowerBI/
│   └── Construction_Analytics.pbix
│
└── .gitignore
```

---

## Database Design & ERD
The `database/ERD_Diagram.png` describes entities and relationships for Projects, Employees, Tasks, TimeSeriesMetrics, Clients, and Resources. The MongoDB schema is organized with collections for `projects`, `employees`, `tasks`, `supplires`, and `audit_logs` to support efficient queries and change tracking.

**Highlights:**
- Project documents contain embedded progress snapshots and references to employees assigned.  
- Metrics collection stores time-series telemetry (dates, KPI values) for trend analysis.  
- Audit logs capture user actions for traceability and debugging.

---

## Real-time Synchronization Strategy
To achieve near-real-time updates between the web app and Power BI dashboards, the system uses one of the following approaches (choose based on infra constraints):

1. **MongoDB Change Streams** — Listen to writes on MongoDB collections and stream changes to a lightweight worker that writes to a connector/CSV or pushes notifications to a dataset refresh endpoint.  
2. **Polling + Lightweight Worker** — Periodically export changed records to a staging table or CSV for Power BI refresh.  

_Note:_ Power BI DirectQuery or a scheduled dataset refresh (e.g., every 5–15 minutes) can make dashboards reflect updates quickly without full manual refreshes.

---

## Example MongoDB Documents (schema snippets)
**projects** document example:
```json
{
  "_id": "proj_001",
  "name": "Central Tower",
  "start_date": "2024-01-10",
  "end_date": "2025-08-31",
  "budget": 1200000,
  "status": "In Progress",
  "progress": 62.5,
  "team": ["emp_012","emp_034"],
  "client_id": "client_09",
  "last_updated": "2025-08-23T10:12:00Z"
}
```

**metrics** document example:
```json
{
  "_id": "m_0001",
  "project_id": "proj_001",
  "date": "2025-08-23",
  "kpi": "daily_hours",
  "value": 480
}
```

---

## Power BI Dashboards (what to look for)
- **Home**: KPI tiles (revenue, OPEX, active projects), trend charts, and high-level alerts.  
- **Employees**: Productivity charts, contribution waterfall, and time allocation per project.  
- **Projects**: Gantt-like progress, budget variance, milestone status, and risk indicators.

Add the `.pbix` file to the `PowerBI/` folder so users can open and test the dashboards locally.

---

## Installation & Local Setup (Developer Quick Start)
1. Clone the repo:
```bash
git clone https://github.com/Mahmoud-Elqalini/Construction-Data-Intelligence-System.git
cd Construction-Data-Intelligence-System/web_app/src
```
2. Create a virtual environment and install dependencies:
```bash
python -m venv .venv
source .venv/bin/activate  # windows: .\.venv\Scripts\activate
pip install -r requirements.txt
```
3. Configure environment variables (`.env`) with your MongoDB connection string, and Power BI refresh endpoint (if used).  
4. Run the Flask app:
```bash
python app.py
```
5. Open Power BI and connect to the provided data export or dataset.

---

## Sample Queries & Useful Scripts
- Aggregation to compute project progress trend (MongoDB aggregation pipeline) can be provided in `database/queries/` for easy reuse.  
- Scripts for generating sample data (useful for demo) can be placed in `scripts/How_to_enter_data.txt`.

---

## Contribution & License
Contributions, improvements, and professional adaptations are welcome.   
---

## Author
**Mahmoud Hamdi** — Data Analyst & Full-stack Analytics Developer
GitHub: https://github.com/Mahmoud-Elqalini
LinkedIn: www.linkedin.com/in/mahmoudelqalini
Email: mahmoudeq02@gmail.com

---

## Files to include in this repository
- `PowerBI/Construction_Analytics.pbix`
- `dashboard_screenshots/home_dashboard.png`
- `dashboard_screenshots/employees_dashboard.png`
- `dashboard_screenshots/projects_dashboard.png`
- `web_app/app_screenshots/web.png`
- `database/ERD_Diagram.png`
- `database/Mapping.png`
- `database/queries/` folder
- `database/scripts/How_to_enter_data.txt`
- `database/Construction Company Database SQL.sql`
- `database/Construction Company Database.txt`
- `web_app/app.py`
