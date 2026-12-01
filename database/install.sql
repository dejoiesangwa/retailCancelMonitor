-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Complete application schema installer
-- Run from the repository root while connected as the project PDB administrator.
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@database/ddl/01_create_tables.sql
@database/ddl/02_add_foreign_keys.sql
@database/ddl/03_create_indexes.sql
@database/ddl/04_create_views.sql
@plsql/triggers/01_pkg_retail_security.sql
@plsql/packages/01_pkg_retail_monitor.sql
@plsql/functions/01_fn_cancellation_rate.sql
@plsql/functions/02_fn_invoice_total.sql
@plsql/functions/03_fn_customer_net_value.sql
@plsql/functions/04_fn_is_restricted_day.sql
@plsql/procedures/01_prc_process_retail_batch.sql
@plsql/procedures/02_prc_print_batch_summary.sql
@plsql/procedures/03_prc_update_product_description.sql
@database/dml/03_seed_holidays.sql
@plsql/triggers/02_invoice_type_guard.sql
@plsql/triggers/03_product_access_guard.sql
@plsql/triggers/04_invoice_access_compound.sql
@plsql/triggers/05_invoice_item_access_guard.sql
@plsql/triggers/06_invoice_audit.sql

PROMPT === Invalid object check ===
SELECT object_name, object_type, status
FROM user_objects
WHERE status <> 'VALID'
ORDER BY object_type, object_name;
