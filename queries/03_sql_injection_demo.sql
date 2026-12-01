-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI bind-variable injection test
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

VARIABLE invoice_input VARCHAR2(100)
BEGIN
  :invoice_input := ''' OR 1=1 --';
END;
/

PROMPT The payload is compared as a value and returns zero rows.
SELECT COUNT(*) AS matched_rows
FROM vw_transaction_detail
WHERE invoice_no = :invoice_input;

PROMPT The Streamlit dashboard uses the same bind-variable pattern.
