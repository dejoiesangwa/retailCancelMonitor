# Final live demonstration runbook

Keep the demonstration short and follow this order.

## 1. Confirm the database identity

```sql
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       SYS_CONTEXT('USERENV', 'SESSION_USER') AS session_user
FROM dual;
```

Expected PDB: `I_202521SEN209_DEJOIE_RCM_DB`.

## 2. Show the data reconciliation

```sql
SELECT source_row_count, status FROM load_batch ORDER BY batch_id DESC FETCH FIRST 1 ROW ONLY;
SELECT row_status, COUNT(*) FROM stg_retail_transaction GROUP BY row_status ORDER BY row_status;
SELECT COUNT(*) AS loaded_lines FROM invoice_item;
```

Explain: 1,000 staged = 994 loaded + 5 duplicates + 1 rejected.

## 3. Show PL/SQL and compilation

Open `plsql/packages/01_pkg_retail_monitor.sql` and point to the explicit cursor,
`BULK COLLECT`, `FORALL`, savepoint, exception handler, and commit/rollback. Then run:

```sql
SELECT object_type, object_name, status
FROM user_objects
WHERE object_type IN ('PACKAGE', 'PACKAGE BODY', 'PROCEDURE', 'FUNCTION', 'TRIGGER')
ORDER BY object_type, object_name;
```

## 4. Demonstrate the security rule

Run `@tests/02_phase6_trigger_tests.sql`. Explain the weekday denial, public-holiday
denial, weekend allowance, and autonomous audit record.

## 5. Demonstrate SQL-injection resistance

Run `@queries/03_sql_injection_demo.sql`, then enter `' OR 1=1 --` in the dashboard's
exact invoice lookup. It returns no rows because the value is a bind variable.

## 6. Switch to the innovation

```powershell
.venv\Scripts\streamlit.exe run innovation\app.py
```

Show the PDB and `RCM_DASHBOARD` user in the sidebar, the five KPIs, one cancellation
table, one quality table, and the Security tab. Finish by stating that Python only reads
protected views; Oracle owns the rules.

## 7. Close with verified results

- 1,000 staged rows
- 994 loaded lines
- 5 duplicates and 1 rejected row
- £16,671.51 gross sales
- £56.15 cancellation value
- £16,615.36 signed net value
- zero invalid PL/SQL objects
