-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase V customer lookup function
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE FUNCTION fn_customer_net_value(
  p_customer_id IN customer.customer_id%TYPE
) RETURN NUMBER AUTHID DEFINER IS
BEGIN
  RETURN pkg_retail_monitor.customer_net_value(p_customer_id);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20203, 'Customer-value lookup failed: ' || SQLERRM);
END fn_customer_net_value;
/

SHOW ERRORS FUNCTION fn_customer_net_value
