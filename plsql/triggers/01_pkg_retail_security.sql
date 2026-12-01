-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI security support package
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PACKAGE pkg_retail_security AUTHID DEFINER AS
  FUNCTION effective_date RETURN DATE;

  FUNCTION is_restricted_day(
    p_check_date IN DATE DEFAULT NULL
  ) RETURN NUMBER;

  PROCEDURE set_test_date(p_test_date IN DATE);
  PROCEDURE clear_test_date;
  PROCEDURE begin_system_action;
  PROCEDURE end_system_action;
  FUNCTION system_action_active RETURN BOOLEAN;

  PROCEDURE log_attempt(
    p_table_name     IN VARCHAR2,
    p_operation_type IN VARCHAR2,
    p_record_key     IN VARCHAR2,
    p_action_result  IN VARCHAR2,
    p_action_message IN VARCHAR2
  );
END pkg_retail_security;
/

SHOW ERRORS PACKAGE pkg_retail_security

CREATE OR REPLACE PACKAGE BODY pkg_retail_security AS
  g_test_date     DATE;
  g_system_action BOOLEAN := FALSE;

  FUNCTION effective_date RETURN DATE IS
  BEGIN
    RETURN TRUNC(NVL(g_test_date, SYSDATE));
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20050, 'Could not determine the security date: ' || SQLERRM);
  END effective_date;

  FUNCTION is_restricted_day(
    p_check_date IN DATE DEFAULT NULL
  ) RETURN NUMBER IS
    l_check_date  DATE := TRUNC(NVL(p_check_date, effective_date));
    l_iso_weekday PLS_INTEGER;
    l_holidays    PLS_INTEGER;
  BEGIN
    l_iso_weekday := l_check_date - TRUNC(l_check_date, 'IW') + 1;
    IF l_iso_weekday BETWEEN 1 AND 5 THEN
      RETURN 1;
    END IF;

    SELECT COUNT(*)
    INTO l_holidays
    FROM holidays
    WHERE holiday_date = l_check_date;

    RETURN CASE WHEN l_holidays > 0 THEN 1 ELSE 0 END;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20051, 'Could not evaluate the business-day rule: ' || SQLERRM);
  END is_restricted_day;

  PROCEDURE set_test_date(p_test_date IN DATE) IS
  BEGIN
    IF UPPER(SYS_CONTEXT('USERENV', 'SESSION_USER')) <> 'DEJOIE_ADMIN' THEN
      RAISE_APPLICATION_ERROR(-20052, 'Only the project administrator may set a test date.');
    END IF;
    IF p_test_date IS NULL THEN
      RAISE_APPLICATION_ERROR(-20053, 'A test date is required.');
    END IF;
    g_test_date := TRUNC(p_test_date);
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END set_test_date;

  PROCEDURE clear_test_date IS
  BEGIN
    g_test_date := NULL;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20054, 'Could not clear the security test date: ' || SQLERRM);
  END clear_test_date;

  PROCEDURE begin_system_action IS
  BEGIN
    g_system_action := TRUE;
  END begin_system_action;

  PROCEDURE end_system_action IS
  BEGIN
    g_system_action := FALSE;
  END end_system_action;

  FUNCTION system_action_active RETURN BOOLEAN IS
  BEGIN
    RETURN g_system_action;
  END system_action_active;

  PROCEDURE log_attempt(
    p_table_name     IN VARCHAR2,
    p_operation_type IN VARCHAR2,
    p_record_key     IN VARCHAR2,
    p_action_result  IN VARCHAR2,
    p_action_message IN VARCHAR2
  ) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO audit_log (
      table_name,
      operation_type,
      record_key,
      action_result,
      action_message
    ) VALUES (
      UPPER(TRIM(p_table_name)),
      UPPER(TRIM(p_operation_type)),
      NVL(SUBSTR(p_record_key, 1, 200), 'STATEMENT'),
      UPPER(TRIM(p_action_result)),
      SUBSTR(p_action_message, 1, 500)
    );
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE_APPLICATION_ERROR(-20055, 'The audit attempt could not be saved: ' || SQLERRM);
  END log_attempt;
END pkg_retail_security;
/

SHOW ERRORS PACKAGE BODY pkg_retail_security
