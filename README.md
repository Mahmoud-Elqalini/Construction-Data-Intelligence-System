# Construction Data Intelligence System

<p>
  <img src="https://img.shields.io/badge/Python-Flask-3776AB?logo=python&logoColor=white" alt="Python and Flask" />
  <img src="https://img.shields.io/badge/PostgreSQL-17_tables-4169E1?logo=postgresql&logoColor=white" alt="PostgreSQL with 17 tables" />
  <img src="https://img.shields.io/badge/Power_BI-3_dashboards-F2C811?logo=powerbi&logoColor=black" alt="Power BI with 3 dashboards" />
</p>

An end-to-end construction operations analytics project that combines a normalized **PostgreSQL database**, a **Flask web application** for operational records, and **Power BI dashboards** for project, employee, and company-level reporting.

The system models the core entities of a construction company—projects, clients, employees, departments, tasks, timesheets, equipment, materials, and suppliers—and turns them into management views for progress, budgets, staffing, and resource usage.

![Home dashboard](dashboard_screenshots/home_dashboard.png)

## Project scope

| Area | Implemented scope |
|---|---:|
| PostgreSQL schema | **17 tables** |
| Flask routes | **4 routes** |
| Web templates | **3 screens** |
| Power BI dashboards | **3 dashboard views** |
| Seed data | Included in the SQL script |
| Database design artifacts | ERD + relational mapping |

## What it does

- **Project management view:** list and search projects with client, manager, location, status, dates, and budget.
- **Project creation:** add a project through the Flask form and persist it in PostgreSQL using parameterized SQL.
- **Client directory:** browse client organizations, contact people, and phone numbers.
- **Employee directory:** group employees by department with job titles and email addresses.
- **Operational data model:** represent assignments and resource usage through junction tables for project tasks, employee projects, employee tasks, project equipment, and project materials.
- **Analytics layer:** use the included Power BI file and dashboard screenshots to explore company KPIs, employee performance, and project progress/budget views.

## Architecture

```mermaid
flowchart LR
    U[Operations user] --> W[Flask web app]
    W -->|Parameterized SQL| P[(PostgreSQL)]
    P --> B[Power BI model]
    B --> H[Home dashboard]
    B --> E[Employees dashboard]
    B --> J[Projects dashboard]
```

The Flask application is the operational entry point for the implemented project/client/employee views. PostgreSQL is the system of record. Power BI provides the analytical layer over the modeled construction data.

## Database design

The schema in [`database/Construction Company Database SQL.sql`](<database/Construction Company Database SQL.sql>) creates and seeds 17 tables:

`role`, `department`, `employee`, `user_account`, `client`, `project`, `tasks`, `project_tasks`, `employee_project`, `employee_task`, `timesheet`, `phone_number`, `equipment`, `project_equipments`, `suppliers`, `materials`, and `project_materials`.

Design highlights:

- Employees belong to departments and can supervise other employees.
- Each project belongs to one client and is managed by one employee.
- Many-to-many relationships are modeled explicitly instead of being embedded as unstructured lists.
- Timesheets connect employees and projects with worked and overtime hours.
- Equipment and materials track cost, status/location, stock, reorder level, and project usage.
- Seed records make the schema and dashboards demonstrable without starting from an empty database.

<details>
<summary><strong>View ERD and relational mapping</strong></summary>

### Entity-relationship diagram

![ERD diagram](database/ERD_Diagram.png)

### Relational mapping

![Relational mapping](database/Mapping.png)

</details>

## Dashboards

### Home — company overview

![Home dashboard](dashboard_screenshots/home_dashboard.png)

### Employees — workforce view

![Employees dashboard](dashboard_screenshots/employees_dashboard.png)

### Projects — delivery and budget view

![Projects dashboard](dashboard_screenshots/projects_dashboard.png)

The editable Power BI report is available at [`PowerBI/Construction_Analytics.pbix`](PowerBI/Construction_Analytics.pbix).

## Web application

![Web application](web_app/app_screenshots/Web.png)

Implemented routes:

| Route | Purpose |
|---|---|
| `GET /projects` | Search and list projects; load client and manager options |
| `POST /add_project` | Insert a new project |
| `GET /clients` | List clients |
| `GET /employees` | List employees grouped by department |

## Repository structure

```text
Construction-Data-Intelligence-System/
├── PowerBI/
│   └── Construction_Analytics.pbix
├── dashboard_screenshots/
│   ├── home_dashboard.png
│   ├── employees_dashboard.png
│   └── projects_dashboard.png
├── database/
│   ├── Construction Company Database SQL.sql
│   ├── Construction Company Database.txt
│   ├── ERD_Diagram.png
│   └── Mapping.png
└── web_app/
    ├── app.py
    ├── requirements.txt
    ├── static/css/style.css
    ├── templates/
    │   ├── clients.html
    │   ├── employees.html
    │   └── project_info.html
    └── app_screenshots/Web.png
```

## Run locally

### 1. Create the database

Create a PostgreSQL database, then run:

```text
database/Construction Company Database SQL.sql
```

The script creates the schema and inserts demonstration data.

### 2. Configure the Flask app

Copy [`web_app/.env.example`](web_app/.env.example) to `web_app/.env` and set your local PostgreSQL values:

```env
DB_HOST=localhost
DB_NAME=Project Tracking System
DB_USER=postgres
DB_PASSWORD=your-local-password
FLASK_SECRET_KEY=replace-with-a-long-random-value
```

### 3. Install and run

```bash
cd web_app
python -m venv .venv
# Windows: .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

Then open the local Flask URL printed in the terminal and visit `/projects`.

### 4. Open the analytics report

Open `PowerBI/Construction_Analytics.pbix` in Power BI Desktop. If Power BI asks for a data-source location, point it to your local PostgreSQL database or refresh it from the seeded database.

## Current limitations

- The web layer currently implements project creation/search plus client and employee listing; it is not full CRUD for every entity.
- Authentication tables are modeled in the schema, but login and role-based authorization are not implemented in the Flask app yet.
- Dashboard refresh depends on the Power BI data-source configuration; there is no change-stream or real-time synchronization worker in this repository.
- The included records are demonstration/seed data, not production company data.

## Author

**Mahmoud Elqalini**  
[GitHub](https://github.com/Mahmoud-Elqalini) · [LinkedIn](https://www.linkedin.com/in/mahmoudelqalini/)
