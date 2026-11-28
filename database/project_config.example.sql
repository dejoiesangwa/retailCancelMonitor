-- Retail Cancellation Monitor
-- Student-specific SQL*Plus substitutions
-- Copy this file to project_config.sql and update every REPLACE value.

DEFINE student_name = 'Dejoie Sangwa'
DEFINE student_id = 'REPLACE_WITH_STUDENT_ID'
DEFINE group_name = 'REPLACE_WITH_GROUP'
DEFINE first_name = 'dejoie'
DEFINE project_short = 'retailcancel'

-- Maximum 30 characters; lowercase letters, digits, and underscores only.
DEFINE pdb_name = 'REPLACE_WITH_PDB_NAME'
DEFINE admin_user = 'dejoie_admin'
DEFINE admin_password = 'dejoie'

DEFINE data_tablespace = 'retailcancel_data'
DEFINE index_tablespace = 'retailcancel_idx'
DEFINE temp_tablespace = 'retailcancel_temp'

-- Update to the actual Oracle XE datafile directory before Phase III execution.
DEFINE pdb_file_name_convert_from = 'C:\app\dejoie\product\21c\oradata\XE\pdbseed'
DEFINE pdb_file_name_convert_to = 'C:\app\dejoie\product\21c\oradata\XE\&pdb_name'

-- Replace xx with the last two digits of the student ID.
DEFINE em_https_port = '55xx'
