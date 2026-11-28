-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Phase III: Configure PDB admin
SET ECHO ON
SET FEEDBACK ON
SET VERIFY ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@database/project_config.sql

ALTER SESSION SET CONTAINER = &pdb_name;

-- The local PDB administrator was created by 01_create_pdb.sql. Re-granting DBA
-- makes the required privilege explicit and makes this script independently auditable.
GRANT DBA TO &admin_user;
ALTER USER &admin_user ACCOUNT UNLOCK;

-- Configure the PDB-specific EM Express HTTPS port required by the lecturer.
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(&em_https_port);

SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = UPPER('&admin_user');

SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS em_express_https_port FROM dual;
