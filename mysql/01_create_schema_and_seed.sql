-- Project Orion: MySQL source database
-- Demo data only. Run in MySQL Workbench.
CREATE DATABASE IF NOT EXISTS plant_data_management_v2;
USE plant_data_management_v2;

CREATE TABLE IF NOT EXISTS projects (
  project_id INT PRIMARY KEY,
  project_name VARCHAR(150) NOT NULL,
  project_location VARCHAR(100),
  project_status VARCHAR(40),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS disciplines (
  discipline_id INT PRIMARY KEY,
  discipline_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS vendors (
  vendor_id INT PRIMARY KEY,
  vendor_name VARCHAR(120) NOT NULL,
  contact_email VARCHAR(150),
  country VARCHAR(80)
);

CREATE TABLE IF NOT EXISTS equipment (
  equipment_id INT PRIMARY KEY,
  tag_number VARCHAR(40) NOT NULL,
  project_id INT NOT NULL,
  discipline_id INT NOT NULL,
  equipment_type VARCHAR(80),
  description VARCHAR(255),
  vendor_id INT NULL,
  design_pressure DECIMAL(10,2) NULL,
  design_temperature DECIMAL(10,2) NULL,
  material_grade VARCHAR(80) NULL,
  equipment_status VARCHAR(40),
  CONSTRAINT fk_equipment_project FOREIGN KEY (project_id) REFERENCES projects(project_id),
  CONSTRAINT fk_equipment_discipline FOREIGN KEY (discipline_id) REFERENCES disciplines(discipline_id),
  CONSTRAINT fk_equipment_vendor FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id),
  INDEX idx_equipment_tag (tag_number)
);

CREATE TABLE IF NOT EXISTS documents (
  document_id INT PRIMARY KEY,
  tag_number VARCHAR(40) NOT NULL,
  document_type VARCHAR(100),
  revision_number VARCHAR(10),
  submission_status VARCHAR(40),
  vendor_id INT NULL,
  CONSTRAINT fk_documents_vendor FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id),
  INDEX idx_documents_tag (tag_number)
);

CREATE TABLE IF NOT EXISTS validation_log (
  log_id INT AUTO_INCREMENT PRIMARY KEY,
  tag_number VARCHAR(40),
  issue_code VARCHAR(50),
  issue_description VARCHAR(255),
  severity VARCHAR(20),
  resolution_status VARCHAR(30) DEFAULT 'Open',
  detected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Clear demo rows in dependency order, then seed the sample records.
DELETE FROM documents;
DELETE FROM equipment;
DELETE FROM vendors;
DELETE FROM disciplines;
DELETE FROM projects;

INSERT INTO projects (project_id, project_name, project_location, project_status) VALUES
(1, 'Project Orion - Chemical Processing Plant', 'Vadodara, India', 'In Progress');

INSERT INTO disciplines (discipline_id, discipline_name) VALUES
(1, 'Mechanical'), (2, 'Electrical'), (3, 'Instrumentation'), (4, 'Piping'), (5, 'Civil');

INSERT INTO vendors (vendor_id, vendor_name, contact_email, country) VALUES
(1, 'Alpha Engineering', 'alpha@example.com', 'India'),
(2, 'Beta Industrial Systems', 'beta@example.com', 'Germany'),
(3, 'Gamma Equipment Ltd', 'gamma@example.com', 'India'),
(4, 'Delta Process Solutions', 'delta@example.com', 'UK');

INSERT INTO equipment
(equipment_id, tag_number, project_id, discipline_id, equipment_type, description, vendor_id,
 design_pressure, design_temperature, material_grade, equipment_status)
VALUES
(1, 'P-101', 1, 1, 'Pump', 'Centrifugal water pump', 1, 12.5, 80, 'SS316', 'Approved'),
(2, 'P-102', 1, 1, 'Pump', 'Chemical transfer pump', 2, 0, 100, 'SS304', 'Pending'),
(3, 'V-101', 1, 1, 'Pressure Vessel', 'Chemical storage vessel', 3, 25, 150, 'SA516', 'Approved'),
(4, 'M-101', 1, 2, 'Motor', 'Industrial electric motor', 1, NULL, 60, 'Cast Iron', 'Approved'),
(5, 'FT-101', 1, 3, 'Transmitter', 'Flow measurement transmitter', 4, 10, 90, 'SS316', 'Pending'),
(6, 'XV-101', 1, 3, 'Control Valve', 'Automatic control valve', 2, 18, 120, NULL, 'Pending'),
(7, 'P-103', 1, 1, 'Pump', 'Cooling water pump', 1, -5, 80, 'SS316', 'Approved'),
(8, 'E-101', 1, 2, 'Electrical Panel', 'Main distribution panel', 3, NULL, 45, 'Steel', 'Approved'),
(9, 'PT-101', 1, 3, 'Transmitter', 'Pressure measurement transmitter', NULL, 20, 100, 'SS316', 'Pending'),
(10, 'PIPE-101', 1, 4, 'Pipeline', 'Process water pipeline', 4, 8, 75, 'Carbon Steel', 'Under Review'),
(11, 'P-101', 1, 1, 'Pump', 'Duplicate equipment tag for validation testing', 2, 12.5, 80, 'SS316', 'Pending');

INSERT INTO documents
(document_id, tag_number, document_type, revision_number, submission_status, vendor_id)
VALUES
(1, 'P-101', 'Equipment Datasheet', 'A', 'Approved', 1),
(2, 'P-101', 'Technical Drawing', 'B', 'Submitted', 1),
(3, 'P-102', 'Equipment Datasheet', 'A', 'Pending', 2),
(4, 'V-101', 'Equipment Datasheet', 'A', 'Approved', 3),
(5, 'FT-101', 'Instrument Datasheet', 'A', 'Submitted', 4),
(6, 'XV-101', 'Technical Drawing', 'A', 'Missing', 2),
(7, 'M-101', 'Motor Specification', 'A', 'Approved', 1),
(8, 'PIPE-101', 'Piping Isometric Drawing', 'B', 'Pending', 4);

-- Useful source-system checks
SELECT 'projects' AS table_name, COUNT(*) AS row_count FROM projects
UNION ALL SELECT 'disciplines', COUNT(*) FROM disciplines
UNION ALL SELECT 'vendors', COUNT(*) FROM vendors
UNION ALL SELECT 'equipment', COUNT(*) FROM equipment
UNION ALL SELECT 'documents', COUNT(*) FROM documents;
