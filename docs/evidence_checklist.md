# Evidence checklist

## Phase III

- PDB exists, is open, and has saved state.
- Connection as the project administrator.
- Default and temporary tablespaces.
- Data, index, and temporary tablespace size and autoextend settings.
- CDB archive-log mode.
- EM Express or SQL Developer DBA view showing the project PDB.

## Phase IV

- Final crow's-foot ERD and editable source.
- Constraint status and validation query.
- Rejected PK, FK, UNIQUE, CHECK, and NOT NULL operations.
- Demonstrations of CASCADE, SET NULL, and NO ACTION.
- Index execution plan before and after.
- Results from each required view.
- Staging count, cleaning counts, final-table counts, and reconciliation.
- No-orphan checks.
- Join, GROUP BY, subquery, and view results.

## Phase V

- [x] Successful package, procedure and function calls.
- [x] Explicit cursor, BULK COLLECT/FORALL and exception demonstrations.
- [x] Savepoint/commit/rollback proof and caller-owned rollback proof.
- [x] Four window-function analyses.
- [x] Zero invalid objects and zero USER_ERRORS.

## Phase VI

- [x] Weekday INSERT, UPDATE and DELETE denied with clear messages.
- [x] Holiday INSERT denied and weekend INSERT allowed.
- [x] Every allowed/denied attempt retained in AUDIT_LOG with user and time.
- [x] Two SQL Trace/TKPROF files and written comparison.
- [x] Read-only account, SQL-injection payload and blocked-DML proof.
- [x] Phase VI report with all eight answers, screenshots and feedback.

## Phase VII

- [x] Complete root README and exact run order.
- [x] Editable business process and ERD plus exported images.
- [x] Eight-stage data-pipeline PNG and source.
- [x] Live Streamlit overview and security screenshots.
- [x] Exactly ten validated presentation slides with speaker notes.
- [x] No committed passwords, `.env`, wallet or source workbook.
