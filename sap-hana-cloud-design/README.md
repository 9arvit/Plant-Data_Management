# SAP HANA Cloud – Conceptual Design (Not Deployed)

This folder documents a proposed future SAP HANA Cloud target for Project Orion.

**Status:** SAP BTP / SAP HANA Cloud trial was unavailable during this project work. No HANA instance was provisioned, no SQL in this folder was executed against SAP HANA, and no live Databricks-to-HANA integration was established.

## Intended flow

MySQL source data → Databricks / PySpark quality processing → Delta tables → CSV hand-off (current prototype) → proposed SAP HANA Cloud curated tables → reporting.

## Contents

- `equipment-schema.sql`: illustrative HANA SQL DDL for a future target.
- `data-mapping.csv`: proposed field mapping from Databricks outputs to HANA tables.
- `integration-workflow.md`: proposed transfer and validation steps.

Treat these as design artefacts, not evidence of a deployed SAP environment.
