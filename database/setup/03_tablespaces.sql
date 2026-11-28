-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Phase III: Tablespaces
SET ECHO ON
SET FEEDBACK ON
SET VERIFY ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@database/project_config.sql

ALTER SESSION SET CONTAINER = &pdb_name;

CREATE TABLESPACE &data_tablespace
  DATAFILE '&pdb_file_name_convert_to\&data_tablespace.01.dbf'
  SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

CREATE TABLESPACE &index_tablespace
  DATAFILE '&pdb_file_name_convert_to\&index_tablespace.01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

CREATE TEMPORARY TABLESPACE &temp_tablespace
  TEMPFILE '&pdb_file_name_convert_to\&temp_tablespace.01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M
  EXTENT MANAGEMENT LOCAL UNIFORM SIZE 1M;

ALTER USER &admin_user
  DEFAULT TABLESPACE &data_tablespace
  TEMPORARY TABLESPACE &temp_tablespace
  QUOTA UNLIMITED ON &data_tablespace
  QUOTA UNLIMITED ON &index_tablespace;
