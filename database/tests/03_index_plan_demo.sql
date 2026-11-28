-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Explain plan before and after date index
SET ECHO ON
SET FEEDBACK ON
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@database/project_config.sql

BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX idx_invoice_date_demo';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE <> -1418 THEN RAISE; END IF;
END;
/

DELETE FROM plan_table WHERE statement_id IN ('RCM_BEFORE_INDEX', 'RCM_AFTER_INDEX');

EXPLAIN PLAN SET STATEMENT_ID = 'RCM_BEFORE_INDEX' FOR
SELECT invoice_no, invoice_date, transaction_type
FROM invoice
WHERE invoice_date >= TIMESTAMP '2011-10-01 00:00:00'
  AND invoice_date < TIMESTAMP '2011-11-01 00:00:00';

PROMPT === Before the invoice-date index ===
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'RCM_BEFORE_INDEX', 'BASIC +PREDICATE'));

CREATE INDEX idx_invoice_date_demo
  ON invoice (invoice_date)
  TABLESPACE &index_tablespace;

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'INVOICE', cascade => TRUE);
END;
/

EXPLAIN PLAN SET STATEMENT_ID = 'RCM_AFTER_INDEX' FOR
SELECT invoice_no, invoice_date, transaction_type
FROM invoice
WHERE invoice_date >= TIMESTAMP '2011-10-01 00:00:00'
  AND invoice_date < TIMESTAMP '2011-11-01 00:00:00';

PROMPT === After the invoice-date index ===
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'RCM_AFTER_INDEX', 'BASIC +PREDICATE'));
