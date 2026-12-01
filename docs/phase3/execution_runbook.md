# Phase III execution runbook

The final Phase III environment is created and verified on the student's local Oracle XE
installation.

## Final personal values

- Student ID: `202521SEN209`
- Group: `I`
- PDB: `i_202521sen209_dejoie_rcm_db` (28 characters)
- Administrator: `dejoie_admin`
- EM Express HTTPS port: `5509`

## Evidence sequence

1. Copy and complete `database/project_config.sql`.
2. Run scripts 01 through 05 from the repository root in SQL*Plus as local SYSDBA.
3. Connect as `dejoie_admin` to the new PDB and capture the connection.
4. Capture the PDB name, username, tablespaces, sizes, autoextend values, and timestamp.
5. Capture `ARCHIVE LOG LIST` at CDB scope.
6. Open EM Express at the configured port or use SQL Developer's DBA panel if EM Express
   is unavailable.
7. Keep secrets out of screenshots where possible and never commit `.env`.

Final verification on 1 December 2026 found the project PDB open `READ WRITE`, the CDB in
`ARCHIVELOG`, all three project tablespaces configured for autoextend, and EM Express on
port `5509`. The captured output is `screenshots/phase3/phase3_verification.txt`.
