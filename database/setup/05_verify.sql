-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Phase III: Verification evidence
SET ECHO ON
SET FEEDBACK ON
SET VERIFY ON
SET LINESIZE 220
SET PAGESIZE 100
SET TRIMSPOOL ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@database/project_config.sql

SPOOL screenshots/phase3/phase3_verification.txt

PROMPT === Evidence timestamp ===
SELECT TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS TZH:TZM') AS captured_at FROM dual;

PROMPT === PDB exists and is open ===
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT name, open_mode, restricted
FROM v$pdbs
WHERE LOWER(name) = LOWER('&pdb_name');

PROMPT === Archive log mode (CDB scope) ===
SELECT name AS cdb_name, log_mode FROM v$database;

PROMPT === PDB user and tablespaces ===
ALTER SESSION SET CONTAINER = &pdb_name;
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name FROM dual;
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = UPPER('&admin_user');

PROMPT === Permanent tablespace sizes and autoextend ===
SELECT tablespace_name,
       ROUND(bytes / 1024 / 1024) AS size_mb,
       autoextensible,
       ROUND(increment_by * block_size / 1024 / 1024) AS next_mb,
       ROUND(maxbytes / 1024 / 1024) AS max_mb
FROM dba_data_files
WHERE tablespace_name IN (UPPER('&data_tablespace'), UPPER('&index_tablespace'))
ORDER BY tablespace_name;

PROMPT === Temporary tablespace size and autoextend ===
SELECT tablespace_name,
       ROUND(bytes / 1024 / 1024) AS size_mb,
       autoextensible,
       ROUND(increment_by * block_size / 1024 / 1024) AS next_mb,
       ROUND(maxbytes / 1024 / 1024) AS max_mb
FROM dba_temp_files
WHERE tablespace_name = UPPER('&temp_tablespace');

PROMPT === User quotas ===
SELECT username, tablespace_name, max_bytes
FROM dba_ts_quotas
WHERE username = UPPER('&admin_user')
ORDER BY tablespace_name;

PROMPT === EM Express HTTPS port ===
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS em_express_https_port FROM dual;

SPOOL OFF
