-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI lookup transaction trace
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET tracefile_identifier = 'RCM_LOOKUP';
EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);

SELECT invoice_no, invoice_date, transaction_type, customer_id
FROM invoice
WHERE invoice_no = (SELECT MIN(invoice_no) FROM invoice);

EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;
