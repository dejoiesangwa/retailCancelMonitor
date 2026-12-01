-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI compound security trigger
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE TRIGGER trg_invoice_access_guard
FOR INSERT OR UPDATE OR DELETE ON invoice
COMPOUND TRIGGER
  g_operation VARCHAR2(10);
  g_system_action BOOLEAN := FALSE;

  BEFORE STATEMENT IS
    l_message VARCHAR2(500);
  BEGIN
    g_operation := CASE
      WHEN INSERTING THEN 'INSERT'
      WHEN UPDATING THEN 'UPDATE'
      ELSE 'DELETE'
    END;
    g_system_action := pkg_retail_security.system_action_active;

    IF NOT g_system_action AND pkg_retail_security.is_restricted_day() = 1 THEN
      l_message := 'INVOICE ' || g_operation ||
        ' is denied on weekdays and registered public holidays.';
      pkg_retail_security.log_attempt(
        'INVOICE', g_operation, 'STATEMENT', 'DENIED', l_message
      );
      RAISE_APPLICATION_ERROR(-20061, l_message);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END BEFORE STATEMENT;

  AFTER STATEMENT IS
  BEGIN
    IF NOT g_system_action THEN
      pkg_retail_security.log_attempt(
        'INVOICE', g_operation, 'STATEMENT', 'ALLOWED',
        'Weekend action allowed by the retail calendar rule.'
      );
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END AFTER STATEMENT;
END trg_invoice_access_guard;
/

SHOW ERRORS TRIGGER trg_invoice_access_guard
