# Phase III execution runbook

The SQL is complete but the final PDB must not be created until the student ID and group
are known. Those values determine the required PDB name and the `55xx` EM Express port.

## Required personal values

- Student ID
- Group: A, B, C, or D
- PDB name following `group_studentid_dejoie_retail_db` and no more than 30 characters
- EM port `55xx`, where `xx` is the final two ID digits

## Evidence sequence

1. Copy and complete `database/project_config.sql`.
2. Run scripts 01 through 05 from the repository root in SQL*Plus as local SYSDBA.
3. Connect as `dejoie_admin` to the new PDB and capture the connection.
4. Capture the PDB name, username, tablespaces, sizes, autoextend values, and timestamp.
5. Capture `ARCHIVE LOG LIST` at CDB scope.
6. Open EM Express at the configured port or use SQL Developer's DBA panel if EM Express
   is unavailable.
7. Keep secrets out of screenshots where possible and never commit `.env`.

The current local XE inspection found `XEPDB1` open and `NOARCHIVELOG`. Phase III's archive
change must happen only on the student's own installation and requires a CDB restart.
