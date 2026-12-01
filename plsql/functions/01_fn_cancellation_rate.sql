-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase V calculation function
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE FUNCTION fn_cancellation_rate(
  p_date_from IN DATE DEFAULT NULL,
  p_date_to   IN DATE DEFAULT NULL
) RETURN NUMBER AUTHID DEFINER IS
BEGIN
  RETURN pkg_retail_monitor.cancellation_rate(p_date_from, p_date_to);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20201, 'Cancellation-rate calculation failed: ' || SQLERRM);
END fn_cancellation_rate;
/

SHOW ERRORS FUNCTION fn_cancellation_rate
