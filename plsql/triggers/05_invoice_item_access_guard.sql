-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI line-item security trigger
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE TRIGGER trg_invoice_item_access_guard
BEFORE INSERT OR UPDATE OR DELETE ON invoice_item
FOR EACH ROW
DECLARE
  l_operation VARCHAR2(10);
  l_key       VARCHAR2(200);
  l_message   VARCHAR2(500);
BEGIN
  IF pkg_retail_security.system_action_active THEN
    RETURN;
  END IF;

  l_operation := CASE
    WHEN INSERTING THEN 'INSERT'
    WHEN UPDATING THEN 'UPDATE'
    ELSE 'DELETE'
  END;
  l_key := 'invoice_item_id=' || NVL(
    TO_CHAR(:NEW.invoice_item_id), TO_CHAR(:OLD.invoice_item_id)
  );

  IF pkg_retail_security.is_restricted_day() = 1 THEN
    l_message := 'INVOICE_ITEM ' || l_operation ||
      ' is denied on weekdays and registered public holidays.';
    pkg_retail_security.log_attempt(
      'INVOICE_ITEM', l_operation, l_key, 'DENIED', l_message
    );
    RAISE_APPLICATION_ERROR(-20062, l_message);
  END IF;

  pkg_retail_security.log_attempt(
    'INVOICE_ITEM', l_operation, l_key, 'ALLOWED',
    'Weekend action allowed by the retail calendar rule.'
  );
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END;
/

SHOW ERRORS TRIGGER trg_invoice_item_access_guard
