-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Phase III: Create PDB
SET ECHO ON
SET FEEDBACK ON
SET VERIFY ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@database/project_config.sql

PROMPT Creating &pdb_name with PDB administrator &admin_user ...
CREATE PLUGGABLE DATABASE &pdb_name
  ADMIN USER &admin_user IDENTIFIED BY "&admin_password"
  ROLES = (DBA)
  FILE_NAME_CONVERT = (
    '&pdb_file_name_convert_from',
    '&pdb_file_name_convert_to'
  );

ALTER PLUGGABLE DATABASE &pdb_name OPEN;
ALTER PLUGGABLE DATABASE &pdb_name SAVE STATE;

SELECT name, open_mode
FROM v$pdbs
WHERE LOWER(name) = LOWER('&pdb_name');
