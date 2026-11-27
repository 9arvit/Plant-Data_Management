-- Project Orion: example SQL checks in MySQL
USE plant_data_management_v2;

-- Duplicate equipment tags
SELECT tag_number, COUNT(*) AS record_count
FROM equipment
GROUP BY tag_number
HAVING COUNT(*) > 1;

-- Missing vendor assignments
SELECT equipment_id, tag_number, equipment_type
FROM equipment
WHERE vendor_id IS NULL;

-- Missing material grade
SELECT equipment_id, tag_number, equipment_type
FROM equipment
WHERE material_grade IS NULL;

-- Invalid pressure values (NULL is allowed for non-pressure equipment)
SELECT equipment_id, tag_number, design_pressure
FROM equipment
WHERE design_pressure IS NOT NULL AND design_pressure <= 0;

-- Outstanding / missing documents
SELECT tag_number, document_type, revision_number, submission_status
FROM documents
WHERE submission_status IN ('Pending', 'Missing')
ORDER BY tag_number;

-- Equipment register with lookup values
SELECT e.equipment_id, e.tag_number, e.equipment_type, e.description,
       v.vendor_name, e.design_pressure, e.design_temperature,
       e.material_grade, e.equipment_status
FROM equipment e
LEFT JOIN vendors v ON e.vendor_id = v.vendor_id
ORDER BY e.tag_number, e.equipment_id;
