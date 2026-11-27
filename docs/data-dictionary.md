# Data Dictionary

## Equipment master

| Field | Meaning |
|---|---|
| equipment_id | Unique sample row identifier |
| tag_number | Engineering equipment tag; duplicate intentionally present in source |
| project_id | Project reference |
| discipline_id | Engineering discipline reference |
| equipment_type | Equipment category |
| description | Short equipment description |
| vendor_id | Vendor reference; nullable to demonstrate missing assignment |
| design_pressure | Design pressure; NULL where not applicable |
| design_temperature | Design temperature |
| material_grade | Material specification; nullable to demonstrate a quality issue |
| equipment_status | Sample approval / review status |

## Validation findings

| Field | Meaning |
|---|---|
| tag_number | Equipment tag associated with the finding |
| issue_code | Machine-readable issue category |
| issue_description | Human-readable explanation |
| severity | Demo severity label |
| affected_records | Number of records associated with the finding |

## Sample caveats

The source dataset intentionally contains a duplicate tag, zero and negative pressure values, a missing vendor, a missing material grade and outstanding document statuses. These are controlled test cases, not real plant defects.
