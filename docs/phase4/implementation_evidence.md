# Phase IV implementation evidence

## Compile and integration test

The scripts were rerun in the final local Oracle XE 21c PDB
`I_202521SEN209_DEJOIE_RCM_DB` on 1 December 2026. The final evidence is under
`screenshots/phase3/`, `screenshots/phase5/`, `screenshots/phase6/` and
`screenshots/innovation/`.

- All final tables, constraints, indexes, seven dashboard views, PL/SQL subprograms and
  six assessed triggers compiled.
- `USER_OBJECTS` reported zero invalid objects.
- The final deterministic project dataset staged exactly 1,000 rows.
- PL/SQL marked 994 rows loaded, five later exact duplicates, and one rejected row.
- The rejected row overlapped missing description, non-positive price, and a
  quantity-direction mismatch.
- The package recorded 253 missing-customer warnings without inventing customer records.
- Normalized reporting contained five cancellation invoices and fifteen valid sale
  invoices.
- Constraint tests demonstrated named not-null, unique, check, and foreign-key failures.
- Referential tests demonstrated `ON DELETE SET NULL`, `ON DELETE CASCADE`, and Oracle's
  default no-action behavior. All temporary test records were rolled back.
- The date-range plan changed from `TABLE ACCESS FULL` to `INDEX RANGE SCAN` after creating
  `IDX_INVOICE_DATE_DEMO`.
- The Streamlit service started on port 8501 and the FastAPI health adapter on port 8000
  while both used the final named PDB through `python-oracledb`.

## Final status

The Phase III–VII evidence checklist is complete. Raw SQL/PLSQL outputs are preserved in
`tests/results/`, both formatted traces are under `trace/`, and the live dashboard displays
the PDB and least-privilege session user.
