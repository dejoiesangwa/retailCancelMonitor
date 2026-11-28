-- Retail Cancellation Monitor application schema installer
-- Run from the repository root while connected as the project PDB administrator.
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@database/ddl/01_create_tables.sql
@database/ddl/02_add_foreign_keys.sql
@database/ddl/03_create_indexes.sql
@database/ddl/04_create_views.sql
@database/plsql/01_pkg_retail_monitor.sql
@database/triggers/01_business_rule_trigger.sql
@database/triggers/02_audit_trigger.sql

PROMPT === Invalid object check ===
SELECT object_name, object_type, status
FROM user_objects
WHERE status <> 'VALID'
ORDER BY object_type, object_name;
