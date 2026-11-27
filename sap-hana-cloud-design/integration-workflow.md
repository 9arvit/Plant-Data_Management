# Proposed Databricks-to-SAP HANA Cloud Workflow

**Design status only – not implemented.**

1. Read the curated Delta table `workspace.default.project_orion_clean_equipment`.
2. Read `workspace.default.project_orion_validation_findings`.
3. Export both outputs to CSV (the prototype has completed this hand-off).
4. In a provisioned SAP HANA Cloud tenant, create the target tables using the reviewed DDL.
5. Load CSVs through an approved import mechanism or a secured integration service.
6. Validate source and target row counts, key uniqueness, NULL handling and numeric precision.
7. Expose a reporting view for downstream reporting.
8. Configure credentials, network access, monitoring and restart/availability controls before production use.

No credentials, endpoints or connection strings are included in this repository.
