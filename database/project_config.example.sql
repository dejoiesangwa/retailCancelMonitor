-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor
-- Retail Cancellation Monitor
-- Student-specific SQL*Plus substitutions
-- Copy this file to project_config.sql and update every REPLACE value.

DEFINE student_name = 'Dejoie Sangwa'
DEFINE student_id = '202521SEN209'
DEFINE group_name = 'I'
DEFINE first_name = 'dejoie'
DEFINE project_short = 'rcm'

-- Maximum 30 characters; lowercase letters, digits, and underscores only.
DEFINE pdb_name = 'i_202521sen209_dejoie_rcm_db'
DEFINE admin_user = 'dejoie_admin'
DEFINE admin_password = 'REPLACE_WITH_LOCAL_LAB_PASSWORD'

DEFINE data_tablespace = 'rcm_data'
DEFINE index_tablespace = 'rcm_idx'
DEFINE temp_tablespace = 'rcm_temp'

-- Update to the actual Oracle XE datafile directory before Phase III execution.
DEFINE pdb_file_name_convert_from = 'C:\app\dejoie\product\21c\oradata\XE\pdbseed'
DEFINE pdb_file_name_convert_to = 'C:\app\dejoie\product\21c\oradata\XE\&pdb_name'

-- Replace xx with the last two digits of the student ID.
DEFINE em_https_port = '5509'
