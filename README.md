# Retail Cancellation Monitor

Retail Cancellation Monitor is an Oracle PL/SQL capstone that loads a controlled 1,000-row retail sample, separates source-defined cancellations from sales, records data-quality exceptions, protects sensitive DML, and presents verified results in a small read-only Python dashboard.

## Student and database identity

| Item | Value |
|---|---|
| Student | Dejoie Sangwa |
| Student ID | `202521SEN209` |
| Group | `I` |
| Course | INSY 8311 – Database Development with PL/SQL |
| Instructor | Eric Maniraguha |
| PDB | `i_202521sen209_dejoie_rcm_db` |
| Schema owner | `dejoie_admin` |
| Dashboard user | `rcm_dashboard` (read-only views) |

## Problem and objectives

The source transaction file mixes completed sales, cancellations, missing identifiers, exact duplicates, and invalid values. Summing it directly can overstate sales and hides whether a result came from clean data. This project keeps the source values in an all-text staging table, lets PL/SQL validate and classify every row, loads only acceptable rows into a normalized schema, and exposes both business measures and quality evidence.

The objectives are to:

1. preserve and document a real public dataset;
2. normalize the flat transaction structure to third normal form;
3. demonstrate named constraints and deliberate referential actions;
4. implement reusable PL/SQL packages, procedures, functions, cursors, exceptions, bulk SQL, transactions, and window analyses;
5. enforce weekday/public-holiday DML rules and audit allowed and denied attempts;
6. provide a secure, explainable dashboard without moving business rules out of Oracle.

## Dataset

The project uses exactly **1,000 transaction rows** from the [UCI Online Retail dataset](https://archive.ics.uci.edu/dataset/352/online%2Bretail) ([DOI](https://doi.org/10.24432/C5BW33)). UCI licenses the dataset under **CC BY 4.0** and defines an invoice number beginning with `C` as a cancellation.

The deterministic sample keeps 21 invoices complete: 16 sale invoices and 5 cancellation invoices. It contains 1,000 staging rows, of which Oracle loads 994, marks 5 as later exact duplicates, and rejects 1 invalid row. Full provenance, hashes, field definitions, and measured conditions are in [data/dataset_card.md](data/dataset_card.md).

The original 541,909-row workbook is a local, gitignored archive only. It is not loaded into the project database. Every submitted result uses [data/raw/retail_1000_rows.csv](data/raw/retail_1000_rows.csv).

## Business process and design

The data operator starts the Python loader; Python transports the eight source values as text; Oracle PL/SQL validates, records issues, and loads the normalized tables; the analyst reads protected views through SQL or the dashboard. The process and exception branches are documented in [docs/business_process/business_process.md](docs/business_process/business_process.md).

- Editable process sources: [Mermaid](docs/diagrams/business_process.mmd) and [diagrams.net](docs/business_process/business_process.drawio)
- Published repository link: <https://github.com/dejoiesangwa/retailCancelMonitor/blob/main/docs/business_process/business_process.drawio>
- 3NF explanation: [docs/design/normalization.md](docs/design/normalization.md)
- ERD source and image: [docs/diagrams/erd.mmd](docs/diagrams/erd.mmd) and [docs/design/erd.png](docs/design/erd.png)
- Data dictionary: [docs/design/data_dictionary.md](docs/design/data_dictionary.md)

Core tables are `COUNTRY`, `CUSTOMER`, `PRODUCT`, `INVOICE`, and `INVOICE_ITEM`. `LOAD_BATCH`, `STG_RETAIL_TRANSACTION`, `DATA_QUALITY_ISSUE`, `ETL_CLEANING_LOG`, `HOLIDAYS`, and `AUDIT_LOG` preserve lineage, quality, calendar, and audit evidence.

## Exact build and run order

Run commands from the repository root.

1. Copy `database/project_config.example.sql` to the ignored `database/project_config.sql`; enter the local lab password and confirm the Oracle datafile paths.
2. In SQL*Plus as SYSDBA, run the numbered Phase III scripts:

   ```sql
   @database/setup/01_create_pdb.sql
   @database/setup/02_create_user.sql
   @database/setup/03_tablespaces.sql
   @database/setup/04_archive_log.sql
   @database/setup/05_verify.sql
   ```

3. Connect to `i_202521sen209_dejoie_rcm_db` as `dejoie_admin`, then install every application object:

   ```sql
   @database/install.sql
   ```

4. Create the Python environment and configure the ignored `.env` from `.env.example`:

   ```powershell
   py -3.12 -m venv .venv
   .venv\Scripts\python.exe -m pip install -r requirements.txt
   ```

5. Confirm the connection and load the committed CSV. `--process` calls the PL/SQL package after staging:

   ```powershell
   .venv\Scripts\python.exe python\loader\check_connection.py
   .venv\Scripts\python.exe python\loader\load_staging.py --csv data\raw\retail_1000_rows.csv --process
   ```

6. Run validation and assessed tests in SQL*Plus as `dejoie_admin`:

   ```sql
   @database/dml/02_validation_queries.sql
   @tests/01_phase5_subprogram_tests.sql
   @tests/02_phase6_trigger_tests.sql
   @plsql/analytics/01_window_analyses.sql
   @queries/03_sql_injection_demo.sql
   ```

7. Create the least-privilege dashboard account as SYSDBA:

   ```sql
   @database/setup/06_dashboard_user.sql
   ```

8. Run the Python security test and dashboard:

   ```powershell
   .venv\Scripts\python.exe tests\03_dashboard_security.py
   .venv\Scripts\streamlit.exe run innovation\app.py
   ```

The compact demonstration order is in [docs/live_demo_runbook.md](docs/live_demo_runbook.md).

## PL/SQL implementation

The canonical assessed source is under `plsql/`:

- `PKG_RETAIL_MONITOR` owns validation and the transactional batch load;
- four standalone functions calculate cancellation rate, invoice total, customer net value, and restricted-calendar status;
- three procedures demonstrate `IN`, `OUT`, and `IN OUT` parameters and caller-owned rollback;
- explicit cursors and `%TYPE`/`%ROWTYPE` make the logic readable and resilient;
- `BULK COLLECT` and `FORALL` process staging results efficiently;
- four window analyses demonstrate ranking, `LAG`, running totals, and percentage share;
- every public subprogram validates inputs and handles exceptions.

Detailed answers and run order are in [plsql/README.md](plsql/README.md). Actual Phase V output is preserved in [tests/results/phase5_results.txt](tests/results/phase5_results.txt).

## Security and auditing

The security package uses an NLS-independent weekday calculation, the `HOLIDAYS` table, and a test-only date override. Simple and compound triggers block direct transaction or product DML on weekdays and public holidays. An autonomous logger records both `ALLOWED` and `DENIED` attempts in `AUDIT_LOG`, including the user, operation, object, time, result, and message.

The dashboard connects as `RCM_DASHBOARD`, which has only `CREATE SESSION` and `SELECT` on seven reporting views. Search values are bind variables, so a payload such as `' OR 1=1 --` is treated as data. Evidence is in [tests/results/phase6_trigger_results.txt](tests/results/phase6_trigger_results.txt), [tests/results/phase6_dashboard_security.txt](tests/results/phase6_dashboard_security.txt), and [docs/phase6_report.pdf](docs/phase6_report.pdf).

## Innovation

The innovation is the **Sales and Cancellation Integrity Dashboard**, a Streamlit interface connected live to Oracle with `python-oracledb`. It places gross sales, cancellation value, signed net value, invoice counts, cancellation products, staging-quality counts, transaction details, and security attempts in one view. Python presents protected Oracle results while PL/SQL remains the source of truth.

Run it locally with `streamlit run innovation/app.py`. Architecture and controls are documented in [innovation/README.md](innovation/README.md).

## Verified results

| Result | Verified value |
|---|---:|
| Source/staging rows | 1,000 |
| Normalized invoice-item rows | 994 |
| Later exact duplicates | 5 |
| Rejected rows | 1 |
| Sale invoices loaded | 15 |
| Cancellation invoices loaded | 5 |
| Gross sales | £16,671.51 |
| Cancellation value | £56.15 |
| Signed net value | £16,615.36 |
| Invalid PL/SQL objects | 0 |

SQL Trace/TKPROF evidence compares an indexed invoice lookup (3 consistent gets, 1 returned row) with the aggregate/window workload (1,549 consistent gets, 15 returned rows). See [trace/comparison.md](trace/comparison.md).

## Repository structure

```text
data/                   Preserved 1,000-row CSV, profiles, and dataset card
database/setup/         PDB, administrator, tablespaces, ARCHIVELOG, verification
database/ddl/           Tables, constraints, indexes, and reporting views
database/dml/           Holiday seed, processing call, and validation queries
plsql/                  Packages, functions, procedures, analytics, and triggers
python/                 Profiling, sampling, connection, and staging loader
innovation/             Live Streamlit dashboard
tests/                  Phase V/VI tests plus actual outputs
trace/                  SQL Trace scripts, TKPROF outputs, and comparison
queries/                Demonstration, auditing, and injection-safe queries
docs/                   Proposal, process, design, pipeline, report, and presentation
screenshots/            Phase III, V, VI, and innovation evidence
```

## Challenges, limitations, and future work

- The sample rates describe the deterministic project sample, not the complete source population.
- UCI documents cancellations, not customer return reasons; the project does not invent reasons or claim predictive capability.
- Local Oracle XE cannot be reached from Vercel unless Oracle is hosted on a network-accessible service. Local Streamlit is the assessed live implementation.
- The lab password is never committed. A stronger secret should be used outside the classroom environment.
- Future work could schedule loads, add role-based analyst accounts, and compare larger time periods after the assessed 1,000-row version is complete.

## References

Chen, D. (2015). *Online Retail* [Dataset]. UCI Machine Learning Repository. <https://doi.org/10.24432/C5BW33>

Oracle. (2021). *Oracle Database PL/SQL Language Reference, 21c*. <https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/>

Oracle. (2025). *python-oracledb documentation*. <https://python-oracledb.readthedocs.io/en/stable/>

Streamlit. (2026). *Streamlit documentation*. <https://docs.streamlit.io/>

Additional research and project decisions are recorded in [docs/research/research_log.md](docs/research/research_log.md).
