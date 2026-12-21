from flask import Flask, request, render_template, flash, redirect, url_for
import psycopg2
import os
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY", os.urandom(24))

# ================== Connect to PostgreSQL ==================
conn = psycopg2.connect(
    host=os.getenv("DB_HOST", "localhost"),
    database=os.getenv("DB_NAME", "Project Tracking System"),
    user=os.getenv("DB_USER", "postgres"),
    password=os.getenv("DB_PASSWORD", ""),
)
cursor = conn.cursor()

# ================== Functions ==================

def add_project(cursor, conn, name, location, status, start_date, end_date, budget, client_id, manager_id):
    try:
        query = """
        INSERT INTO project (project_name, location, status, start_date, end_date, budget, client_id, manager_id)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """
        cursor.execute(query, (name, location, status, start_date, end_date, budget, client_id, manager_id))
        conn.commit()
        flash("Project added successfully", "success")
    except Exception as e:
        flash(f"Database error: {e}", "danger")

def get_projects(search=""):
    cursor.execute("""
        SELECT p.project_name, p.location, p.status, p.start_date, p.end_date, p.budget,
               c.client_name, e.full_name
        FROM project p
        LEFT JOIN client c ON p.client_id = c.client_id
        LEFT JOIN employee e ON p.manager_id = e.employee_id
        WHERE p.project_name ILIKE %s
        ORDER BY p.project_name
    """, (f"%{search}%",))
    rows = cursor.fetchall()
    projects = []
    for r in rows:
        projects.append({
            'name': r[0],
            'location': r[1],
            'status': r[2],
            'start_date': r[3],
            'end_date': r[4],
            'budget': r[5],
            'client_name': r[6],
            'manager_name': r[7]
        })
    return projects

def get_clients():
    cursor.execute("SELECT client_id, client_name FROM client")
    rows = cursor.fetchall()
    return [{'id': r[0], 'name': r[1]} for r in rows]

def get_employees():
    cursor.execute("SELECT employee_id, full_name FROM employee")
    rows = cursor.fetchall()
    return [{'id': r[0], 'name': r[1]} for r in rows]

# ================== Routes ==================

@app.route('/projects')
def projects():
    search_query = request.args.get('search', '')  # We get the search value from the URL
    projects_list = get_projects(search_query)
    clients_list = get_clients()
    employees_list = get_employees()
    return render_template(
        'project_info.html',
        projects=projects_list,
        clients=clients_list,
        employees=employees_list,
        search_query=search_query
    )

@app.route('/add_project', methods=['POST'])
def submit_project():
    name = request.form['project_name']
    location = request.form['location']
    status = request.form['status']
    start_date = request.form['start_date']
    end_date = request.form['end_date']
    budget = request.form['budget']
    client_id = request.form['client']
    manager_id = request.form['manager']

    add_project(cursor, conn, name, location, status, start_date, end_date, budget, client_id, manager_id)
    return redirect(url_for('projects'))

@app.route('/clients')
def clients():
    cursor.execute("SELECT client_name, organization_type, phone_number, contact_person FROM client")
    clients_data = cursor.fetchall()
    return render_template('clients.html', clients=clients_data)

@app.route('/employees')
def employees():
    cursor.execute("""
        SELECT e.full_name, e.email, e.job_title, d.department_name
        FROM employee e
        LEFT JOIN department d ON e.department_id = d.department_id
        ORDER BY d.department_name, e.full_name
    """)
    rows = cursor.fetchall()

    employees_by_dept = {}
    for name, email, job_title, dept in rows:
        if dept not in employees_by_dept:
            employees_by_dept[dept] = []
        employees_by_dept[dept].append({
            "name": name,
            "email": email,
            "job_title": job_title
        })

    return render_template('employees.html', employees=employees_by_dept)

# ================== Run Flask ==================
if __name__ == '__main__':
    app.run(debug=os.getenv('FLASK_DEBUG', '0') == '1')
