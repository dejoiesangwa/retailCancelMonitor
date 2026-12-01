-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI least-privilege dashboard account
SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@database/project_config.sql

DEFINE dashboard_user = 'rcm_dashboard'
ACCEPT dashboard_password CHAR PROMPT 'Dashboard password (input hidden): ' HIDE

ALTER SESSION SET CONTAINER = &pdb_name;

DECLARE
  l_user_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO l_user_count
  FROM dba_users
  WHERE username = UPPER('&dashboard_user');

  IF l_user_count = 0 THEN
    EXECUTE IMMEDIATE
      'CREATE USER &dashboard_user IDENTIFIED BY "&dashboard_password"';
  ELSE
    EXECUTE IMMEDIATE
      'ALTER USER &dashboard_user IDENTIFIED BY "&dashboard_password" ACCOUNT UNLOCK';
  END IF;
END;
/
GRANT CREATE SESSION TO &dashboard_user;

GRANT SELECT ON &admin_user..vw_transaction_detail TO &dashboard_user;
GRANT SELECT ON &admin_user..vw_daily_sales_summary TO &dashboard_user;
GRANT SELECT ON &admin_user..vw_customer_invoice_masked TO &dashboard_user;
GRANT SELECT ON &admin_user..vw_data_quality_summary TO &dashboard_user;
GRANT SELECT ON &admin_user..vw_dashboard_bounds TO &dashboard_user;
GRANT SELECT ON &admin_user..vw_dashboard_countries TO &dashboard_user;
GRANT SELECT ON &admin_user..vw_audit_security_summary TO &dashboard_user;

SELECT grantee, privilege, table_name
FROM dba_tab_privs
WHERE grantee = UPPER('&dashboard_user')
ORDER BY table_name, privilege;

UNDEFINE dashboard_password
