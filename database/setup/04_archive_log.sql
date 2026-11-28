-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Phase III: Archive logging
SET ECHO ON
SET FEEDBACK ON
SET VERIFY ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@database/project_config.sql

ALTER SESSION SET CONTAINER = CDB$ROOT;
ARCHIVE LOG LIST;
SELECT log_mode FROM v$database;

-- ARCHIVELOG protects the whole container database because redo is generated and
-- archived by the CDB instance, not independently by one pluggable database.
-- A PDB therefore cannot be switched to ARCHIVELOG on its own. Changing the mode
-- requires SYSDBA and a restart of the entire CDB, so never do this on a shared server.

-- LOCAL-INSTALLATION STEPS (uncomment only if LOG_MODE is NOARCHIVELOG):
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ARCHIVE LOG LIST;
