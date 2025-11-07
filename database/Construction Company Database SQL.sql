-- PostgreSQL DDL for the ERD you provided
-- Run as a single script. Adjust types/lengths as needed.

-- 1. Roles
CREATE TABLE role (
  role_id       SERIAL PRIMARY KEY,
  role_name     VARCHAR(150) NOT NULL,
  description   TEXT
);

-- 2. Department
CREATE TABLE department (
  department_id       SERIAL PRIMARY KEY,
  department_name     VARCHAR(150) NOT NULL,
  description         TEXT, 
  manager_id          INT
);


-- 3. Employees
CREATE TABLE employee (
  employee_id           SERIAL PRIMARY KEY,
  full_name             VARCHAR(200) NOT NULL,
  email                 VARCHAR(150),
  job_title             VARCHAR(100),
  department_id         INT,
  salary                NUMERIC(14,2),
  hire_date             DATE,
  employee_status       VARCHAR(50),
  supervisor_id         INT, -- self-reference if you want manager/supervisor
  CONSTRAINT fk_employee_supervisor FOREIGN KEY (supervisor_id) REFERENCES employee(employee_id),
  CONSTRAINT fk_department FOREIGN KEY (department_id) REFERENCES department(department_id)

);

ALTER TABLE employee
ADD COLUMN gender VARCHAR(10) CHECK (gender IN ('Male', 'Female'));


-- Department -> Employee (manager)
ALTER TABLE department
ADD CONSTRAINT fk_manager_id FOREIGN KEY (manager_id)
REFERENCES employee(employee_id);

-- 4. User accounts (linked to employees)
CREATE TABLE user_account (
  user_id     SERIAL PRIMARY KEY,
  username    VARCHAR(100) NOT NULL UNIQUE,
  password    VARCHAR(255) NOT NULL, -- hashed password
  employee_id INT NOT NULL,
  role_id     INT,
  CONSTRAINT fk_user_emp FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE CASCADE,
  CONSTRAINT fk_user_role FOREIGN KEY (role_id) REFERENCES role(role_id)
);

-- 5. Clients
CREATE TABLE client (
  client_id    SERIAL PRIMARY KEY,
  client_name  VARCHAR(200) NOT NULL,
  organization_type VARCHAR(100),
  phone_number VARCHAR(50),
  contact_person VARCHAR(150),
  email        VARCHAR(150),
  address      TEXT
);

-- 6. Projects
CREATE TABLE project (
  project_id   SERIAL PRIMARY KEY,
  project_name VARCHAR(200) NOT NULL,
  location     VARCHAR(200),
  status       VARCHAR(50),
  budget       NUMERIC(16,2),
  start_date   DATE,
  end_date     DATE,
  client_id    INT,
  manager_id   INT, -- links to employee who manages the project
  CONSTRAINT fk_project_client FOREIGN KEY (client_id) REFERENCES client(client_id),
  CONSTRAINT fk_project_manager FOREIGN KEY (manager_id) REFERENCES employee(employee_id)
);

-- 7. Tasks
CREATE TABLE tasks (
  task_id     SERIAL PRIMARY KEY,
  task_name   VARCHAR(200) NOT NULL,
  description TEXT,
  status      VARCHAR(50),
  start_date  DATE,
  end_date    DATE
);


-- 8. project_tasks, Link between project and task_templates (if you want templates per project)
CREATE TABLE project_tasks(
  project_id  INT NOT NULL,
  task_id     INT NOT NULL,
  PRIMARY KEY (project_id, task_id),
  CONSTRAINT fk_ptt_project FOREIGN KEY (project_id) REFERENCES project(project_id) ON DELETE CASCADE,
  CONSTRAINT fk_ptt_task FOREIGN KEY (task_id) REFERENCES tasks(task_id) ON DELETE CASCADE
);

-- 9. Employee <-> Project (many-to-many) - membership/assignment table
CREATE TABLE employee_project (
  employee_id INT NOT NULL,
  project_id  INT NOT NULL,
  PRIMARY KEY (employee_id, project_id),
  CONSTRAINT fk_ep_employee FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE CASCADE,
  CONSTRAINT fk_ep_project FOREIGN KEY (project_id) REFERENCES project(project_id) ON DELETE CASCADE
);

-- 10. Employee <-> Task (many-to-many) - assignment of employees to tasks
CREATE TABLE employee_task (
  employee_id INT NOT NULL,
  task_id     INT NOT NULL,
  PRIMARY KEY (employee_id, task_id),
  CONSTRAINT fk_et_employee FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE CASCADE,
  CONSTRAINT fk_et_task FOREIGN KEY (task_id) REFERENCES tasks(task_id) ON DELETE CASCADE
);

-- 11. Timesheets
CREATE TABLE timesheet (
  timesheet_id   SERIAL PRIMARY KEY,
  ts_date        DATE NOT NULL,
  remarks        TEXT,
  hourly_rate NUMERIC(10,2) DEFAULT 0,
  hours_worked   NUMERIC(6,2) DEFAULT 0,
  overtime_hours NUMERIC(6,2) DEFAULT 0,
  project_id     INT, -- optional direct link to one project
  employee_id    INT,
  CONSTRAINT fk_ts_employee FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE CASCADE,
  CONSTRAINT fk_ts_project FOREIGN KEY (project_id) REFERENCES project(project_id)
);

-- 12. Phone numbers (if multiple phone numbers per employee)
CREATE TABLE phone_number (
  employee_id INT NOT NULL,
  phone       VARCHAR(50) NOT NULL,
  PRIMARY KEY (employee_id, phone),
  CONSTRAINT fk_phone_employee FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE CASCADE
);

-- 13. Equipment
CREATE TABLE equipment (
  equipment_id SERIAL PRIMARY KEY,
  equipment_name VARCHAR(200) NOT NULL,
  type           VARCHAR(100),
  serial_number  VARCHAR(150),
  purchase_date  DATE,
  status         VARCHAR(50),
  current_location VARCHAR(200),
  daily_cost     NUMERIC(12,2)
);

-- 14. Project <-> Equipment (which equipment assigned to which project)
CREATE TABLE project_equipments (
  equipment_id INT NOT NULL,
  project_id   INT NOT NULL,
  days_used    INT NOT NULL, 
  PRIMARY KEY (equipment_id, project_id),
  CONSTRAINT fk_pe_equipment FOREIGN KEY (equipment_id) REFERENCES equipment(equipment_id) ON DELETE CASCADE,
  CONSTRAINT fk_pe_project FOREIGN KEY (project_id) REFERENCES project(project_id) ON DELETE CASCADE
);


-- 15. Suppliers
CREATE TABLE suppliers (
  supplier_id  SERIAL PRIMARY KEY,
  supplier_name VARCHAR(200) NOT NULL,
  payment_terms VARCHAR(200),
  tax_number    VARCHAR(100),
  notes         TEXT,
  email         VARCHAR(150),
  address       TEXT,
  phone_number  VARCHAR(50),
  contact_person VARCHAR(150)
);

-- 16. Materials
CREATE TABLE materials (
  material_id   SERIAL PRIMARY KEY,
  material_name VARCHAR(200) NOT NULL,
  unit_price    NUMERIC(12,2),
  quantity      NUMERIC(12,2) DEFAULT 0,
  available     BOOLEAN DEFAULT TRUE,
  reorder_level  NUMERIC(12,2),
  last_updated_date DATE,
  supplier_id   INT NOT NULL,
  CONSTRAINT fk_material_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- 17. Project <-> Materials (materials used in a project)
CREATE TABLE project_materials (
  project_id  INT NOT NULL,
  material_id INT NOT NULL,
  qty_used    NUMERIC(12,2) DEFAULT 0,
  PRIMARY KEY (project_id, material_id),
  CONSTRAINT fk_pm_project FOREIGN KEY (project_id) REFERENCES project(project_id) ON DELETE CASCADE,
  CONSTRAINT fk_pm_material FOREIGN KEY (material_id) REFERENCES materials(material_id) ON DELETE RESTRICT
);


INSERT INTO role (role_name, description)
VALUES 
('Admin', 'System administrator with full access'),
('Project Manager', 'Manages projects and teams'),
('Engineer', 'Responsible for project execution'),
('Accountant', 'Handles financial records'),
('HR Officer', 'Manages employee data and recruitment');

select * from role


INSERT INTO department (department_name, description)
VALUES
('Engineering', 'Handles all engineering projects'),
('Accounting', 'Manages company finances'),
('HR', 'Human resources and recruitment'),
('Procurement', 'Handles suppliers and materials'),
('Maintenance', 'Responsible for equipment and upkeep');

select * from department

-- Update department with manager_id
UPDATE department
SET manager_id = 1
WHERE department_name = 'Engineering';

UPDATE department
SET manager_id = 20
WHERE department_name = 'Procurement';

UPDATE department
SET manager_id = 55
WHERE department_name = 'Maintenance';

UPDATE department
SET manager_id = 6
WHERE department_name = 'Accounting';

UPDATE department
SET manager_id = 15
WHERE department_name = 'HR';

INSERT INTO client (client_name, organization_type, phone_number, contact_person, email, address) VALUES
('ABC Construction', 'Private', '0123456789', 'John Doe', 'john@abc.com', '123 Street, City'),
('City Council', 'Government', '0112233445', 'Jane Smith', 'jane@city.gov', '456 Avenue, City'),
('Delta Builders', 'Private', '0109988776', 'Ahmed Khaled', 'ahmed@delta.com', '789 Road, City'),
('Green Energy', 'Private', '0123344556', 'Laila Hassan', 'laila@greenenergy.com', '12 Green St, City'),
('Urban Developers', 'Private', '0111122233', 'Omar Nabil', 'omar@urban.com', '34 Urban Rd, City'),
('River Authority', 'Government', '0105566778', 'Mona Adel', 'mona@river.gov', '56 River Lane, City'),
('Sunrise Estates', 'Private', '0126677889', 'Tamer Fathy', 'tamer@sunrise.com', '78 Sunrise Blvd, City'),
('Metro Housing', 'Private', '0117788990', 'Rania Saad', 'rania@metro.com', '90 Metro St, City'),
('National Roads', 'Government', '0108899001', 'Khaled Youssef', 'khaled@roads.gov', '23 Main Rd, City'),
('Blue Sky Constructions', 'Private', '0129900112', 'Hana Mostafa', 'hana@bluesky.com', '45 Blue Ave, City'),
('Techno Build', 'Private', '0112233446', 'Sami Zaki', 'sami@techno.com', '67 Tech Rd, City'),
('Central Authority', 'Government', '0103344556', 'Dina Fawzy', 'dina@central.gov', '89 Central St, City'),
('Future Builders', 'Private', '0124455667', 'Mohamed Samir', 'mohamed@future.com', '101 Future Rd, City'),
('Coastal Development', 'Private', '0115566778', 'Sara Adel', 'sara@coastal.com', '121 Coastline, City'),
('Mega Projects', 'Private', '0106677889', 'Youssef Hossam', 'youssef@mega.com', '141 Mega Blvd, City');

select * from client
 
INSERT INTO employee (full_name, email, job_title, department_id, salary, hire_date, employee_status, gender)
SELECT
    (ARRAY['Ahmed','Mohamed','Sara','Omar','Youssef','Fatma','Mona','Ali','Hassan','Nadia','Khaled','Eman','Salma','Mahmoud','Huda'])[floor(random()*15)+1]
    || ' ' ||
    (ARRAY['Ali','Hassan','Ibrahim','Mahmoud','Saleh','Othman','Gaber','Fahmy','Yehia','Lotfy','Khalil','Mostafa','Tawfik','El Sayed','Farid'])[floor(random()*15)+1] AS full_name,
    'emp' || g || '@company.com',
    (ARRAY['Engineer','Technician','Accountant','Manager','Supervisor','Coordinator'])[floor(random()*6)+1],
    floor(random()*5)+1,
    round((random()*10000 + 5000)::numeric, 2),
    CURRENT_DATE - (random()*1825)::int,
    (ARRAY['Active','On Leave','Resigned'])[floor(random()*3)+1],
    (ARRAY['Male','Female'])[floor(random()*2)+1]
FROM generate_series(1,100) g;

select * from employee


INSERT INTO project (project_name, location, status, budget, start_date, end_date, client_id, manager_id) VALUES
('Mall Construction', 'Downtown', 'In Progress', 1500000, '2025-01-01', '2025-12-31', 1, 5),
('Bridge Renovation', 'River Area', 'Planned', 500000, '2025-06-01', '2025-11-30', 2, 5),
('Office Complex', 'City Center', 'In Progress', 1200000, '2025-02-01', '2025-10-31', 3, 10),
('Residential Towers', 'Uptown', 'Planned', 2000000, '2025-03-01', '2025-12-31', 4, 11),
('Industrial Park', 'Suburb', 'In Progress', 1800000, '2025-01-15', '2025-11-30', 5, 5),
('Hospital Construction', 'North City', 'Planned', 2500000, '2025-04-01', '2025-12-31', 6, 10),
('School Renovation', 'East District', 'In Progress', 600000, '2025-02-15', '2025-09-30', 7, 11),
('Shopping Center', 'West End', 'Planned', 1400000, '2025-05-01', '2025-11-30', 8, 5),
('City Roads Upgrade', 'Downtown', 'In Progress', 700000, '2025-01-20', '2025-08-31', 9, 5),
('Warehouse Expansion', 'Industrial Area', 'Planned', 900000, '2025-03-15', '2025-10-31', 10, 11),
('Tech Hub', 'Business Park', 'In Progress', 1600000, '2025-04-01', '2025-12-15', 11, 10),
('Airport Terminal', 'Airport Zone', 'Planned', 3000000, '2025-06-01', '2025-12-31', 12, 5),
('Power Plant', 'South City', 'In Progress', 2800000, '2025-02-01', '2025-11-30', 13, 10),
('River Dam', 'River Area', 'Planned', 3500000, '2025-05-01', '2025-12-31', 2, 11),
('Luxury Villas', 'Beachside', 'In Progress', 2200000, '2025-03-01', '2025-12-31', 14, 11),
('Metro Station', 'City Center', 'Planned', 1800000, '2025-04-15', '2025-12-15', 9, 5),
('Shopping Mall Expansion', 'West End', 'In Progress', 1300000, '2025-01-25', '2025-09-30', 1, 10),
('Office Renovation', 'Downtown', 'Planned', 400000, '2025-05-01', '2025-08-31', 3, 11),
('Community Center', 'Suburb', 'In Progress', 500000, '2025-02-15', '2025-09-30', 6, 10),
('Bridge Expansion', 'North City', 'Planned', 1200000, '2025-06-01', '2025-12-31', 12, 5);

select * from project
 
-- 25 Tasks
INSERT INTO tasks (task_name, description, status, start_date, end_date) VALUES
('Foundation Laying', 'Prepare and lay foundations', 'Pending', '2025-01-05', '2025-02-28'),
('Structural Framing', 'Build structural frame of building', 'Pending', '2025-02-01', '2025-03-31'),
('Electrical Installation', 'Install all electrical wiring', 'Pending', '2025-03-05', '2025-04-30'),
('Plumbing Works', 'Install plumbing systems', 'Pending', '2025-03-10', '2025-05-15'),
('Roof Construction', 'Build roof structure', 'Pending', '2025-04-01', '2025-05-20'),
('Interior Finishing', 'Interior walls, painting, flooring', 'Pending', '2025-05-01', '2025-07-15'),
('Exterior Finishing', 'Facade, windows, exterior paint', 'Pending', '2025-05-05', '2025-07-30'),
('HVAC Installation', 'Install heating, ventilation, and AC', 'Pending', '2025-06-01', '2025-08-15'),
('Landscaping', 'Outdoor garden and green areas', 'Pending', '2025-07-01', '2025-08-31'),
('Site Preparation', 'Clear and prepare site', 'Pending', '2025-01-02', '2025-01-20'),
('Bridge Foundation', 'Prepare foundation for bridge', 'Pending', '2025-06-05', '2025-07-20'),
('Bridge Pillars', 'Construct main pillars', 'Pending', '2025-07-01', '2025-08-31'),
('Bridge Decking', 'Build bridge deck', 'Pending', '2025-08-01', '2025-09-30'),
('Road Paving', 'Lay asphalt for roads', 'Pending', '2025-01-15', '2025-03-15'),
('Road Marking', 'Paint lines and markings', 'Pending', '2025-03-20', '2025-04-05'),
('Parking Area Construction', 'Build parking lots', 'Pending', '2025-04-01', '2025-05-15'),
('Security Systems', 'Install CCTV and alarms', 'Pending', '2025-05-01', '2025-06-15'),
('Lighting Installation', 'Install outdoor and indoor lights', 'Pending', '2025-06-01', '2025-07-10'),
('Waterproofing', 'Apply waterproofing materials', 'Pending', '2025-07-01', '2025-08-15'),
('Furniture Installation', 'Install furniture and fittings', 'Pending', '2025-08-01', '2025-09-15'),
('Elevator Installation', 'Install elevators and lifts', 'Pending', '2025-03-01', '2025-05-01'),
('Window Glazing', 'Install glass windows', 'Pending', '2025-04-01', '2025-05-15'),
('Ceiling Works', 'Install false ceilings', 'Pending', '2025-05-10', '2025-06-20'),
('Painting', 'Paint walls and ceilings', 'Pending', '2025-06-01', '2025-07-15'),
('Final Inspection', 'Final inspection and handover', 'Pending', '2025-08-15', '2025-09-30');

select * from tasks
 
-- Expanded Project_Tasks linking multiple tasks to multiple projects
INSERT INTO project_tasks (project_id, task_id)
SELECT DISTINCT
    floor(random()*20+1) AS project_id,
    floor(random()*25+1) AS task_id
FROM generate_series(1,200) g
WHERE floor(random()*25+1) IS NOT NULL
LIMIT 100;

select * from project_tasks

-- Employee_Project: Assign multiple employees to multiple projects
INSERT INTO employee_project (employee_id, project_id)
SELECT DISTINCT
    floor(random()*100+1) AS employee_id,
    floor(random()*20+1) AS project_id
FROM generate_series(1,300) g
LIMIT 150;

select * from employee_project

-- Employee_Task: Assign multiple employees to multiple tasks
INSERT INTO employee_task (employee_id, task_id)
SELECT DISTINCT
    floor(random()*100+1),
    floor(random()*25+1)
FROM generate_series(1,300) g
LIMIT 150;

select * from employee_task

-- Suppliers
INSERT INTO suppliers (supplier_name, payment_terms, tax_number, notes, email, address, phone_number, contact_person) VALUES
('Global Steel Supplies', 'Net 30', 'TAX1001', 'Main steel supplier', 'contact@globalsteel.com', '123 Industrial Rd, Cairo', '+20 2 12345678', 'Ahmed Ali'),
('Delta Cement Co.', 'Net 45', 'TAX1002', 'Cement supplier for major projects', 'sales@deltacement.com', '45 Delta St, Alexandria', '+20 3 23456789', 'Sara Mahmoud'),
('Concrete Solutions', 'Net 30', 'TAX1003', 'Specialized in ready-mix concrete', 'info@concretesolutions.com', '78 Nile Ave, Giza', '+20 2 34567890', 'Mohamed Hassan'),
('Advanced Paints', 'Net 15', 'TAX1004', 'Paint and finishing materials', 'support@advancedpaints.com', '12 Color Rd, Cairo', '+20 2 45678901', 'Laila Fathy'),
('Electric Hub', 'Net 30', 'TAX1005', 'Electrical supplies', 'sales@electrichub.com', '33 Power St, Alexandria', '+20 3 56789012', 'Omar Youssef'),
('Plumbing World', 'Net 30', 'TAX1006', 'Plumbing materials', 'info@plumbingworld.com', '21 Pipe Ln, Giza', '+20 2 67890123', 'Hana Samir'),
('Roofing Experts', 'Net 45', 'TAX1007', 'Roofing and insulation materials', 'contact@roofingexperts.com', '56 Roof St, Cairo', '+20 2 78901234', 'Khaled Nabil'),
('HVAC Solutions', 'Net 30', 'TAX1008', 'HVAC systems and parts', 'support@hvacsolutions.com', '89 Air Rd, Alexandria', '+20 3 89012345', 'Mona Farid'),
('Glass & Glazing', 'Net 30', 'TAX1009', 'Windows and glazing materials', 'sales@glassglazing.com', '77 Clear St, Giza', '+20 2 90123456', 'Youssef Karim'),
('Concrete Tools', 'Net 15', 'TAX1010', 'Construction tools and equipment', 'info@concretetools.com', '44 Tool Ave, Cairo', '+20 2 91234567', 'Fatma Adel'),
('Industrial Timber', 'Net 30', 'TAX1011', 'Wood and timber materials', 'sales@industrialtimber.com', '90 Wood Rd, Alexandria', '+20 3 92345678', 'Hussein Amin'),
('Safety First Supplies', 'Net 30', 'TAX1012', 'Safety equipment and PPE', 'support@safetyfirst.com', '12 Safe St, Giza', '+20 2 93456789', 'Nadia Samir'),
('Masonry Materials', 'Net 45', 'TAX1013', 'Bricks, blocks, and masonry', 'contact@masonrymaterials.com', '56 Brick Lane, Cairo', '+20 2 94567890', 'Mahmoud Tarek'),
('Lighting World', 'Net 30', 'TAX1014', 'Lighting and electrical fixtures', 'info@lightingworld.com', '33 Light St, Alexandria', '+20 3 95678901', 'Salma Hossam'),
('Flooring Co.', 'Net 30', 'TAX1015', 'Flooring materials and tiles', 'sales@flooringco.com', '78 Floor Ave, Giza', '+20 2 96789012', 'Amr Fawzy');

select * from suppliers

-- Equipment
INSERT INTO equipment (equipment_name, type, serial_number, purchase_date, status, current_location, daily_cost) VALUES
('Tower Crane', 'Crane', 'CRN-1001', '2022-01-15', 'Available', 'Cairo Yard', 1500.00),
('Excavator', 'Excavator', 'EXC-1002', '2021-11-20', 'In Use', 'Site 1', 1200.00),
('Concrete Mixer', 'Mixer', 'MIX-1003', '2022-03-05', 'Available', 'Giza Depot', 800.00),
('Bulldozer', 'Bulldozer', 'BLD-1004', '2021-12-10', 'Under Maintenance', 'Cairo Yard', 1300.00),
('Dump Truck', 'Truck', 'TRK-1005', '2022-02-01', 'Available', 'Alexandria Depot', 900.00),
('Forklift', 'Forklift', 'FRK-1006', '2022-04-15', 'In Use', 'Site 3', 500.00),
('Scissor Lift', 'Lift', 'LFT-1007', '2022-05-10', 'Available', 'Cairo Yard', 400.00),
('Backhoe Loader', 'Loader', 'BHL-1008', '2021-10-20', 'In Use', 'Site 2', 1100.00),
('Compactor', 'Compactor', 'CMP-1009', '2022-01-25', 'Available', 'Giza Depot', 700.00),
('Crane Truck', 'Crane', 'CRN-1010', '2022-06-15', 'Available', 'Cairo Yard', 1600.00),
('Concrete Pump', 'Pump', 'PMP-1011', '2022-07-01', 'In Use', 'Site 4', 900.00),
('Tower Scaffold', 'Scaffold', 'SCF-1012', '2021-09-05', 'Available', 'Alexandria Depot', 300.00),
('Road Roller', 'Roller', 'RLR-1013', '2022-03-20', 'In Use', 'Site 5', 1000.00),
('Mini Excavator', 'Excavator', 'EXC-1014', '2022-02-28', 'Available', 'Cairo Yard', 700.00),
('Mobile Crane', 'Crane', 'CRN-1015', '2022-05-30', 'Available', 'Giza Depot', 1400.00),
('Concrete Vibrator', 'Vibrator', 'VBR-1016', '2021-12-12', 'In Use', 'Site 6', 200.00),
('Dump Truck XL', 'Truck', 'TRK-1017', '2022-01-18', 'Available', 'Cairo Yard', 1000.00),
('Hydraulic Jack', 'Jack', 'JCK-1018', '2022-04-22', 'Available', 'Site 2', 150.00),
('Grader', 'Grader', 'GRD-1019', '2022-03-12', 'In Use', 'Site 1', 1300.00),
('Wheel Loader', 'Loader', 'LDR-1020', '2022-06-10', 'Available', 'Giza Depot', 1200.00);

select * from equipment

-- Materials without unit
INSERT INTO materials (material_name, unit_price, quantity, available, reorder_level, last_updated_date, supplier_id) VALUES
('Cement', 120.00, 500, TRUE, 100, '2025-09-01', 2),
('Steel Rods', 1500.00, 200, TRUE, 50, '2025-09-01', 1),
('Sand', 50.00, 1000, TRUE, 200, '2025-09-01', 3),
('Gravel', 70.00, 800, TRUE, 150, '2025-09-01', 3),
('Paint - White', 200.00, 300, TRUE, 50, '2025-09-01', 4),
('Paint - Blue', 220.00, 200, TRUE, 50, '2025-09-01', 4),
('Copper Wiring', 500.00, 100, TRUE, 20, '2025-09-01', 5),
('PVC Pipes', 80.00, 400, TRUE, 100, '2025-09-01', 6),
('Roof Tiles', 15.00, 1000, TRUE, 200, '2025-09-01', 7),
('Air Ducts', 300.00, 150, TRUE, 30, '2025-09-01', 8),
('Glass Panels', 400.00, 80, TRUE, 20, '2025-09-01', 9),
('Concrete Mixer Tools', 1500.00, 10, TRUE, 2, '2025-09-01', 10),
('Wooden Planks', 250.00, 500, TRUE, 100, '2025-09-01', 11),
('Safety Helmets', 50.00, 200, TRUE, 50, '2025-09-01', 12),
('Safety Gloves', 20.00, 300, TRUE, 50, '2025-09-01', 12),
('Bricks', 2.00, 10000, TRUE, 2000, '2025-09-01', 13),
('Concrete Blocks', 5.00, 5000, TRUE, 1000, '2025-09-01', 13),
('LED Lights', 120.00, 400, TRUE, 50, '2025-09-01', 14),
('Ceramic Tiles', 30.00, 1000, TRUE, 200, '2025-09-01', 15),
('Plaster', 100.00, 500, TRUE, 100, '2025-09-01', 4),
('Insulation Sheets', 250.00, 200, TRUE, 50, '2025-09-01', 7),
('Concrete Sealant', 180.00, 150, TRUE, 30, '2025-09-01', 4),
('Electrical Conduits', 50.00, 300, TRUE, 50, '2025-09-01', 5),
('Switches & Sockets', 25.00, 500, TRUE, 100, '2025-09-01', 5),
('PVC Fittings', 15.00, 400, TRUE, 50, '2025-09-01', 6),
('Roof Nails', 5.00, 10000, TRUE, 2000, '2025-09-01', 7),
('Air Filters', 80.00, 200, TRUE, 50, '2025-09-01', 8),
('Tempered Glass', 500.00, 50, TRUE, 10, '2025-09-01', 9),
('Concrete Vibrators', 1200.00, 15, TRUE, 5, '2025-09-01', 10),
('Floor Tiles', 35.00, 1000, TRUE, 200, '2025-09-01', 15);

select * from materials

-- Phone Numbers for Employees
INSERT INTO phone_number (employee_id, phone) VALUES
(1, '+20 100000001'),
(1, '+20 100000002'),
(2, '+20 100000003'),
(2, '+20 100000004'),
(3, '+20 100000005'),
(4, '+20 100000006'),
(4, '+20 100000007'),
(5, '+20 100000008'),
(5, '+20 100000009'),
(6, '+20 100000010'),
(7, '+20 100000011'),
(7, '+20 100000012'),
(8, '+20 100000013'),
(9, '+20 100000014'),
(9, '+20 100000015'),
(10, '+20 100000016'),
(11, '+20 100000017'),
(12, '+20 100000018'),
(13, '+20 100000019'),
(14, '+20 100000020'),
(15, '+20 100000021'),
(16, '+20 100000022'),
(17, '+20 100000023'),
(18, '+20 100000024'),
(19, '+20 100000025'),
(20, '+20 100000026');

INSERT INTO project_equipments (equipment_id, project_id, days_used)
SELECT DISTINCT
    floor(random()*20 + 1),  
    floor(random()*20 + 1), 
	floor(random() * 30 + 1)
FROM generate_series(1,200)  
LIMIT 100;                  

select * from project_equipments

DO $$
DECLARE
    proj INT;
    mat_count INT;
    m INT;
BEGIN
    FOR proj IN 1..20 LOOP
        mat_count := floor(random()*4 + 3); -- بين 3 و7 مواد لكل مشروع
        FOR m IN 1..mat_count LOOP
            INSERT INTO project_materials (project_id, material_id, qty_used)
            SELECT proj, mid, round((random()*500 + 20)::numeric, 2)
            FROM (
                SELECT floor(random()*25 + 1) AS mid
            ) sub
            WHERE NOT EXISTS (
                SELECT 1 FROM project_materials 
                WHERE project_id = proj AND material_id = sub.mid
            )
            LIMIT 1;
        END LOOP;
    END LOOP;
END $$;

-- User Accounts linked to Employees
INSERT INTO user_account (username, password, employee_id, role_id) VALUES
('admin_john', 'hashedpassword1', 1, 1),    -- Admin
('engineer_ahmed', 'hashedpassword2', 2, 3),
('engineer_sara', 'hashedpassword3', 3, 3),
('engineer_mona', 'hashedpassword4', 4, 3),
('engineer_hossam', 'hashedpassword5', 5, 3),
('accountant_laila', 'hashedpassword6', 6, 4),
('engineer_omar', 'hashedpassword7', 7, 3),
('engineer_yasmin', 'hashedpassword8', 8, 3),
('accountant_samir', 'hashedpassword9', 9, 4),
('engineer_mohamed', 'hashedpassword10', 10, 3),
('engineer_alaa', 'hashedpassword11', 11, 3),
('engineer_dina', 'hashedpassword12', 12, 3),
('engineer_khaled', 'hashedpassword13', 13, 3),
('engineer_samia', 'hashedpassword14', 14, 3),
('accountant_hussein', 'hashedpassword15', 15, 4),
('engineer_rania', 'hashedpassword16', 16, 3),
('engineer_tamer', 'hashedpassword17', 17, 3),
('engineer_mai', 'hashedpassword18', 18, 3),
('accountant_ahmed', 'hashedpassword19', 19, 4),
('engineer_noha', 'hashedpassword20', 20, 3);

select * from user_account

-- Timesheets: Employee working hours on projects
INSERT INTO timesheet (ts_date, remarks, hours_worked, overtime_hours, project_id, employee_id)
SELECT
    CURRENT_DATE - (random()*365)::int,
    'Daily log entry',
    round((random()*8)::numeric),
    round((random()*3)::numeric),
    floor(random()*20+1),
    floor(random()*100+1)
FROM generate_series(1,200);

UPDATE timesheet t
SET hourly_rate = CASE d.department_name
    WHEN 'Engineering'  THEN round((random() * 80 + 120)::numeric, 2)   -- 120–200
    WHEN 'Accounting'   THEN round((random() * 50 + 100)::numeric, 2)   -- 100–150
    WHEN 'HR'           THEN round((random() * 40 + 80)::numeric, 2)    -- 80–120
    WHEN 'Procurement'  THEN round((random() * 50 + 90)::numeric, 2)    -- 90–140
    WHEN 'Maintenance'  THEN round((random() * 60 + 70)::numeric, 2)    -- 70–130
    ELSE round((random() * 50 + 50)::numeric, 2)                        -- fallback
END
FROM employee e
JOIN department d ON e.department_id = d.department_id
WHERE t.employee_id = e.employee_id;


select * from timesheet
