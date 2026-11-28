# Retail Cancellation Monitor proposal

**Student:** Dejoie Sangwa
**Student ID:** `REPLACE_WITH_STUDENT_ID`
**Group:** `REPLACE_WITH_GROUP`
**Course:** INSY 8311, Database Development with PL/SQL

## Problem and motivation

Online retail transaction files can contain completed sales, cancellations, missing
customer identifiers, duplicate rows, and values that do not match the expected business
direction. A report that sums every record without validation can overstate sales or hide
operational problems. Retail organizations therefore need a clear way to separate sales
from cancellations and to see whether the underlying records passed defined quality rules.

The project uses exactly 1,000 rows selected reproducibly from the UCI Online Retail
dataset. The original source archive contains 541,909 rows, but it is never loaded into
Oracle and is excluded from the repository. The 1,000 project rows retain 21 complete
invoices: 16 sale invoices and 5 cancellations. They include 253 rows without a customer
ID, 5 later exact duplicates, 1 row with a non-positive price, and 1 negative-quantity row
whose invoice does not begin with `C`.

## Proposed solution

Retail Cancellation Monitor will preserve the source workbook unchanged and load a
reproducible invoice-level sample into an all-text Oracle staging table. A PL/SQL package
will validate formats, classify source-defined cancellations, count issues, mark later
exact duplicates, and load valid rows into normalized tables. Reporting views will show
gross sales, cancellation value, signed net value, and data-quality summaries. A small
Streamlit interface will read those views through `python-oracledb`.

Python will perform source transport and presentation only. Oracle PL/SQL will own the
business rules, transaction processing, error handling, reusable functions, cursor-based
reports, and auditing. This separation keeps the examination focus on database development.

## Objectives

1. Preserve and document a real public dataset with more than 500 records.
2. Convert the flat transaction structure into a clear third-normal-form design.
3. Demonstrate named primary, foreign, unique, check, and not-null constraints.
4. Validate and load source rows through a traceable PL/SQL process.
5. Distinguish sales from `C`-prefixed cancellations in reusable reporting views.
6. Demonstrate packages, procedures, functions, cursors, exceptions, and triggers.
7. Provide a simple live dashboard without duplicating Oracle rules in Python.

## Scope and database design

The core entities are `COUNTRY`, `CUSTOMER`, `PRODUCT`, `INVOICE`, and `INVOICE_ITEM`.
Supporting tables are `LOAD_BATCH`, `STG_RETAIL_TRANSACTION`, `DATA_QUALITY_ISSUE`,
`ETL_CLEANING_LOG`, and `AUDIT_LOG`. The design preserves anonymous invoices by allowing
`INVOICE.CUSTOMER_ID` to remain null. It does not invent an “unknown customer” record.

Referential actions demonstrate three choices. Deleting an invoice cascades to its lines.
Deleting a customer sets the optional invoice reference to null. Referenced countries and
products use Oracle's default no-action behavior. Oracle does not support `ON UPDATE
CASCADE`, so the project uses stable keys.

## Innovation

The Sales and Cancellation Integrity Dashboard places commercial measures and quality
evidence on the same screen. Users can filter by date and country, compare gross sales with
cancellation value and signed net value, inspect products affected by cancellations, and
review counted staging issues. This is useful because the dashboard shows both the result
and whether the loaded data passed the defined rules.

## Feasibility and evaluation

The project uses Oracle XE 21c, SQL, PL/SQL, and Python. The project CSV keeps complete
invoices and contains exactly 1,000 transaction lines. Evaluation will cover compilation status, constraint failures,
referential actions, before-and-after query plans, row-count reconciliation, PL/SQL output,
and dashboard connection health.

## Main risks and controls

- The detailed instructions for later phases have not yet been released. The repository
  separates setup, DDL, DML, PL/SQL, triggers, tests, and UI so new requirements can be
  added without redesigning the core.
- A demonstration sample can misrepresent population rates. The sampler selects complete
  invoices in deterministic random order and only guarantees a small minimum number of
  cancellations. Reports must state when they use the sample.
- `C` identifies cancellations, not necessarily customer product returns. Terminology in
  the schema and UI remains “cancellation.”
- The actual PDB name and EM Express port require the student's group and ID. Scripts keep
  these values centralized and will not guess them.
