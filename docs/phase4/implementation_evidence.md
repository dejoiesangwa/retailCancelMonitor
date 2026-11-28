# Phase IV implementation evidence

## Compile and integration test

The scripts were executed in an isolated local Oracle XE 21c schema inside `XEPDB1` on
27 November 2026. This is development evidence, not a replacement for the student's final
PDB screenshots.

- All ten tables, eight foreign keys, nine initial explicit indexes, four views, one
  package specification/body, and two triggers compiled.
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
- The Streamlit service started and returned HTTP 200 with health body `ok` while connected
  to Oracle through `python-oracledb`.

## Final evidence still required

The lecturer requires evidence from the correctly named student PDB. After student ID and
group are supplied, rerun the scripts and capture the checklist in
`docs/evidence_checklist.md`. Do not submit screenshots from the temporary compile schema.
