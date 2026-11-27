# Databricks notebook source
# Project Orion - Plant Engineering Data Validation
# Import this .py file into Databricks as a source notebook, or copy cells into a Python notebook.
# Input CSVs are in data/source/ and outputs are Delta tables in workspace.default.

from pyspark.sql import functions as F
from pyspark.sql.window import Window

# COMMAND ----------
# Set this to the folder where you upload the CSVs in your Databricks workspace.
# Example: /Workspace/Users/<your-email>/
BASE_PATH = "/Workspace/Users/REPLACE_WITH_YOUR_EMAIL"

equipment_pd = __import__("pandas").read_csv(f"{BASE_PATH}/equipment_source.csv")
vendors_pd = __import__("pandas").read_csv(f"{BASE_PATH}/vendors.csv")
documents_pd = __import__("pandas").read_csv(f"{BASE_PATH}/documents.csv")

equipment_df = spark.createDataFrame(equipment_pd)
vendors_df = spark.createDataFrame(vendors_pd)
documents_df = spark.createDataFrame(documents_pd)

print("Equipment:", equipment_df.count())
print("Vendors:", vendors_df.count())
print("Documents:", documents_df.count())

# COMMAND ----------
# Duplicate tag findings (one finding per duplicated tag group)
duplicate_tags = (
    equipment_df.groupBy("tag_number").count()
    .filter(F.col("count") > 1)
    .select(
        "tag_number",
        F.lit("DUPLICATE_TAG").alias("issue_code"),
        F.lit("Equipment tag appears more than once").alias("issue_description"),
        F.lit("High").alias("severity"),
        F.col("count").alias("affected_records")
    )
)

missing_vendor = (
    equipment_df.filter(F.col("vendor_id").isNull())
    .select(
        "tag_number",
        F.lit("MISSING_VENDOR").alias("issue_code"),
        F.lit("Vendor information is missing").alias("issue_description"),
        F.lit("Medium").alias("severity"),
        F.lit(1).alias("affected_records")
    )
)

missing_material = (
    equipment_df.filter(F.col("material_grade").isNull())
    .select(
        "tag_number",
        F.lit("MISSING_MATERIAL").alias("issue_code"),
        F.lit("Material specification is missing").alias("issue_description"),
        F.lit("Medium").alias("severity"),
        F.lit(1).alias("affected_records")
    )
)

invalid_pressure = (
    equipment_df.filter(
        F.col("design_pressure").isNotNull() & (F.col("design_pressure") <= 0)
    )
    .select(
        "tag_number",
        F.lit("INVALID_PRESSURE").alias("issue_code"),
        F.lit("Design pressure must be greater than zero").alias("issue_description"),
        F.lit("High").alias("severity"),
        F.lit(1).alias("affected_records")
    )
)

document_issues = (
    documents_df.filter(F.col("submission_status").isin("Missing", "Pending"))
    .select(
        "tag_number",
        F.when(F.col("submission_status") == "Missing", "DOCUMENT_MISSING")
         .otherwise("DOCUMENT_PENDING").alias("issue_code"),
        F.concat(F.lit("Document submission status: "), F.col("submission_status"))
         .alias("issue_description"),
        F.lit("Medium").alias("severity"),
        F.lit(1).alias("affected_records")
    )
)

validation_findings = (
    duplicate_tags
    .unionByName(missing_vendor)
    .unionByName(missing_material)
    .unionByName(invalid_pressure)
    .unionByName(document_issues)
)

display(validation_findings)
print("Validation findings:", validation_findings.count())  # Expected: 8

# COMMAND ----------
# Deduplicate by tag, retaining the lowest equipment_id.
# Keep NULL design_pressure for equipment where pressure is not applicable.
window_spec = Window.partitionBy("tag_number").orderBy("equipment_id")

deduplicated_df = (
    equipment_df
    .withColumn("row_number", F.row_number().over(window_spec))
    .filter(F.col("row_number") == 1)
    .drop("row_number")
)

clean_equipment_df = deduplicated_df.filter(
    F.col("vendor_id").isNotNull()
    & F.col("material_grade").isNotNull()
    & (F.col("design_pressure").isNull() | (F.col("design_pressure") > 0))
)

print("Source equipment:", equipment_df.count())           # Expected: 11
print("Clean equipment:", clean_equipment_df.count())     # Expected: 6
print("Rejected equipment rows:", equipment_df.count() - clean_equipment_df.count())  # Expected: 5

# COMMAND ----------
# Persist as Delta tables. Confirm that workspace.default is writable in your workspace.
(validation_findings.write.format("delta").mode("overwrite")
 .saveAsTable("workspace.default.project_orion_validation_findings"))

(clean_equipment_df.write.format("delta").mode("overwrite")
 .saveAsTable("workspace.default.project_orion_clean_equipment"))

# COMMAND ----------
# Verify saved Delta tables
saved_findings = spark.table("workspace.default.project_orion_validation_findings")
saved_clean = spark.table("workspace.default.project_orion_clean_equipment")

print("Saved clean equipment:", saved_clean.count())  # Expected: 6
print("Saved findings:", saved_findings.count())       # Expected: 8
display(saved_clean)
display(saved_findings)

# COMMAND ----------
# Simple acceptance rate (not an overall quality score)
source_count = equipment_df.count()
clean_count = clean_equipment_df.count()
acceptance_rate = (clean_count / source_count) * 100 if source_count else 0

print(f"Clean record acceptance rate: {acceptance_rate:.2f}%")  # Expected: 54.55%
