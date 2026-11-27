# Project Orion – Plant Engineering Data Management

A small portfolio prototype for engineering master-data management and data-quality validation in a fictional chemical processing facility in Vadodara, India.

> **Project scope and transparency:** MySQL schema/sample data and Databricks PySpark validation were implemented in the learning environment. CSV outputs were exported from the saved Delta tables. Jaspersoft Studio setup and the equipment report are in progress. SAP HANA Cloud and SAP Datasphere were not provisioned or connected; the `sap-hana-cloud-design/` folder contains conceptual design artefacts only. This is not an SAP-sponsored project and does not represent a production deployment.

## Objectives

- Maintain project, discipline, vendor, equipment and document master data.
- Ingest CSV datasets into Databricks.
- Apply data-quality checks using PySpark.
- Create curated Delta tables.
- Prepare structured outputs for reporting and a proposed future enterprise database.

## Architecture

```mermaid
flowchart TD
    A[MySQL source database] -->|CSV hand-off| B[Databricks]
    B --> C[PySpark validation and cleaning]
    C --> D[Delta: clean equipment]
    C --> E[Delta: validation findings]
    D --> F[CSV export]
    E --> F
    F --> G[Jaspersoft Studio reporting - in progress]
    F -. proposed future target .-> H[SAP HANA Cloud - conceptual design only]
```

## Implemented sample results

| Metric | Result |
|---|---:|
| Source equipment records | 11 |
| Clean equipment records | 6 |
| Rejected equipment rows | 5 |
| Validation findings | 8 |
| Clean-record acceptance rate | 54.55% |

The acceptance rate is `6 / 11 × 100`. It is a simple row acceptance rate, not an overall engineering quality score.

## Validation rules

- Duplicate equipment tag detection (one finding per duplicate tag group).
- Missing vendor assignment.
- Missing material grade.
- Design pressure less than or equal to zero (NULL is allowed for equipment where pressure is not applicable).
- Pending or missing document submission status.

## Repository structure

```text
mysql/                    MySQL schema, seed data and example queries
databricks/               PySpark notebook source
data/source/              Synthetic source CSVs
data/processed/           Curated equipment and findings CSVs
sap-hana-cloud-design/    Conceptual HANA schema, mapping and workflow
jaspersoft/               Report setup notes and future report artefacts
docs/                     Data dictionary and project notes
screenshots/              Add genuine screenshots of your own execution
```

## Run locally / reproduce

1. Open `mysql/01_create_schema_and_seed.sql` in MySQL Workbench and execute it in a demo database.
2. Upload the CSV files in `data/source/` to your Databricks workspace.
3. Import `databricks/project_orion_validation.py` as a source notebook or copy its cells into a Python notebook.
4. Replace `BASE_PATH` with the folder containing your uploaded CSV files.
5. Run the notebook. It writes:
   - `workspace.default.project_orion_validation_findings`
   - `workspace.default.project_orion_clean_equipment`
6. Compare the resulting counts with the sample results above.

## Data notice

All names, vendors, contacts, equipment and facility details are fictional demonstration data. The email addresses use `example.com`. Do not treat the sample engineering values as real design specifications or use them for operational decisions.

## Current limitations

- MySQL-to-Databricks transfer in this prototype uses CSV files, not a live connector.
- The Databricks notebook uses Pandas to read Workspace files before creating Spark DataFrames; this is suitable only for this small demonstration dataset.
- HANA DDL and integration mapping are conceptual and have not been executed or tested in an SAP HANA tenant.
- Jaspersoft report layout is under development; add the actual `.jrxml` and exported PDF only after creating and testing them.
- SAP Datasphere is not implemented.

## Suggested next steps

- Finish the Jaspersoft equipment register and data-quality report.
- Add genuine screenshots of MySQL, Databricks and Jaspersoft execution.
- If an SAP HANA environment becomes available, provision a test schema and validate the conceptual DDL and load process.
