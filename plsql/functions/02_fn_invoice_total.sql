-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase V invoice lookup function
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE FUNCTION fn_invoice_total(
  p_invoice_no IN invoice.invoice_no%TYPE
) RETURN NUMBER AUTHID DEFINER IS
BEGIN
  RETURN pkg_retail_monitor.invoice_total(p_invoice_no);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20202, 'Invoice-total lookup failed: ' || SQLERRM);
END fn_invoice_total;
/

SHOW ERRORS FUNCTION fn_invoice_total
