-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI calendar validation function
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE FUNCTION fn_is_restricted_day(
  p_check_date IN DATE DEFAULT NULL
) RETURN NUMBER AUTHID DEFINER IS
BEGIN
  RETURN pkg_retail_security.is_restricted_day(p_check_date);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20204, 'Restricted-day validation failed: ' || SQLERRM);
END fn_is_restricted_day;
/

SHOW ERRORS FUNCTION fn_is_restricted_day
