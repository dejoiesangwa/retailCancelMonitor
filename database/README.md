# Oracle build and run order

Run every command from the repository root.

## One-time PDB setup

Complete `database/project_config.sql`, connect as local SYSDBA, and run the five scripts
under `database/setup/` as described in that folder's README.

## Application schema

Connect to the project PDB as `dejoie_admin`, then run:

```sql
@database/install.sql
```

This installs tables, foreign keys, indexes, views, the PL/SQL package, and triggers.

## Load and process

From PowerShell with `.env` configured:

```powershell
.venv\Scripts\python.exe python\loader\check_connection.py
.venv\Scripts\python.exe python\loader\load_staging.py --process
```

Then in SQL*Plus:

```sql
@database/dml/02_validation_queries.sql
@database/tests/01_constraint_tests.sql
@database/tests/02_referential_action_tests.sql
@database/tests/03_index_plan_demo.sql
@queries/01_exam_demo.sql
```

Every intentional failure is caught and explained. Test rows are rolled back.
