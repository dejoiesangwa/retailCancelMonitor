# Retail Cancellation Monitor

Retail Cancellation Monitor is an Oracle PL/SQL capstone project for monitoring historical online retail sales, cancellations, and data-quality exceptions. It separates completed sales from source-defined cancellations so reporting does not overstate transaction value.

## Student

- Name: Dejoie Sangwa
- Student ID: `REPLACE_WITH_STUDENT_ID`
- Group: `REPLACE_WITH_GROUP`
- Course: INSY 8311 Database Development with PL/SQL
- Instructor: Eric Maniraguha

## Problem

Transaction files can mix ordinary sales, cancellations, missing identifiers, and unusual quantities. Reporting directly from the raw file can therefore overstate activity or hide data-quality problems. This project loads the data through a controlled staging process, validates it in Oracle, stores valid records in normalized tables, and exposes live monitoring views.

## Objectives

The main objective is to build a small Oracle database that distinguishes retail sales from cancellations and produces traceable transaction summaries.

Specific objectives are to:

1. preserve and profile the original public dataset;
2. normalize retail transactions into related Oracle tables;
3. validate and load source records through a text-based staging table;
4. implement reusable PL/SQL procedures, functions, cursors, packages, exceptions, and audit triggers;
5. provide a live Python dashboard connected to Oracle.

## Data source

The project uses exactly **1,000 transaction rows** selected reproducibly from the UCI Machine Learning Repository Online Retail dataset. The selected rows retain 21 complete invoices, so no invoice is cut in half. UCI documents an invoice number beginning with `C` as a cancellation. The dataset is licensed under CC BY 4.0.

- Dataset: https://archive.ics.uci.edu/dataset/352/online+retail
- DOI: https://doi.org/10.24432/C5BW33

The original 541,909-row workbook is a local, gitignored source archive only. It is never loaded into Oracle. The committed and preserved project dataset is `data/raw/retail_1000_rows.csv`, and every database, PL/SQL, test, and dashboard result uses only those 1,000 rows.

## Innovation

The innovation is a live Sales and Cancellation Integrity Dashboard built with Streamlit and connected directly to Oracle using `python-oracledb`. It displays sales value, cancellation value, signed net transaction value, cancellation trends, affected products, and unresolved data-quality issues.

Python presents results and performs source loading. Oracle views and PL/SQL retain the business rules.

## Technology

- Oracle Database XE 21c
- Oracle SQL and PL/SQL
- Python
- `python-oracledb`
- Streamlit
- `openpyxl` for reading the source workbook

## Planned database objects

Core tables:

- `COUNTRY`
- `CUSTOMER`
- `PRODUCT`
- `INVOICE`
- `INVOICE_ITEM`

Supporting tables:

- `LOAD_BATCH`
- `STG_RETAIL_TRANSACTION`
- `DATA_QUALITY_ISSUE`
- `ETL_CLEANING_LOG`
- `AUDIT_LOG`

## Repository structure

```text
data/                  Raw source, working sample, and dataset card
database/setup/        PDB, user, tablespace, and verification scripts
database/ddl/          Tables, constraints, indexes, and views
database/dml/          Staging, cleaning, and normalized loading
database/plsql/        Procedures, functions, cursors, and packages
database/triggers/     Restriction and audit triggers
database/tests/        Constraint, referential-action, and validation tests
docs/                  Research, proposal, process, design, and presentations
innovation/            Streamlit dashboard and run instructions
python/                 Dataset profiler, sampler, and Oracle loader
queries/                Demonstration and reporting queries
screenshots/            Required execution evidence
```

## Build order

1. Copy `database/project_config.example.sql` to `database/project_config.sql` and fill the student-specific values.
2. Run the numbered scripts in `database/setup/` as documented in `database/setup/README.md`.
3. Connect to the project PDB as the project administrator.
4. Run the DDL scripts in `database/ddl/`.
5. Install Python dependencies with `python -m pip install -r requirements.txt`.
6. Run `python/profile_and_sample.py` to reproduce the dataset profile and working sample.
7. Run `python/loader/load_staging.py` to load the sample into the staging table.
8. Run `database/install.sql`, load with `--process`, then run the validation and test scripts.
9. Configure the dashboard environment and run `streamlit run innovation/app.py`.

Detailed commands and expected evidence are provided in each folder.

## Project status

The repository contains the implementation foundation for Phases 0-IV and modular PL/SQL, auditing, and innovation components for the remaining roadmap phases. Future lecturer instructions for Phases V-VII must be compared with the existing implementation before final submission.

## Hosting

- Local full dashboard: `streamlit run innovation/app.py`
- Vercel ASGI dashboard: `api/index.py`, configured by `pyproject.toml`
- Deployment instructions: `docs/deployment/vercel.md`

Vercel cannot reach an Oracle XE service running at `localhost` on a personal computer.
The hosted dashboard requires the schema on a network-accessible Oracle database and the
Oracle connection values configured as Vercel environment variables.

## References

References are maintained in `docs/research/research_log.md`.
