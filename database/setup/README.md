# Phase III setup

These scripts implement the lecturer's Phase III requirements for Oracle XE 21c using
Dejoie Sangwa's final identity values.

## Before running

1. Copy `database/project_config.example.sql` to `database/project_config.sql`.
2. Enter only the local password and confirm the Oracle datafile paths. The supplied
   example already contains ID `202521SEN209`, Group `I`, PDB
   `i_202521sen209_dejoie_rcm_db`, and EM Express port `5509`.
3. Open SQL*Plus as a Windows user who may connect as local SYSDBA.

## Run order

```sql
sqlplus / as sysdba
@database/setup/01_create_pdb.sql
@database/setup/02_create_user.sql
@database/setup/03_tablespaces.sql
@database/setup/04_archive_log.sql
@database/setup/05_verify.sql
```

`04_archive_log.sql` checks the current mode. Its restart-changing commands are
commented out deliberately. Uncomment them only on the student's own local Oracle
installation, never on a shared laboratory server.

The verification script spools evidence to `screenshots/phase3/phase3_verification.txt`.
Take the required EM Express or SQL Developer screenshots separately because they
must visibly show the student's PDB, username, tablespaces, date, and time.
