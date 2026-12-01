-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI invoice row audit trigger
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE TRIGGER trg_invoice_audit
AFTER INSERT OR UPDATE OR DELETE ON invoice
FOR EACH ROW
DECLARE
  l_operation audit_log.operation_type%TYPE;
  l_key       audit_log.record_key%TYPE;
  l_old       VARCHAR2(4000);
  l_new       VARCHAR2(4000);
BEGIN
  IF INSERTING THEN
    l_operation := 'INSERT';
  ELSIF UPDATING THEN
    l_operation := 'UPDATE';
  ELSE
    l_operation := 'DELETE';
  END IF;

  l_key := 'invoice_id=' || NVL(TO_CHAR(:NEW.invoice_id), TO_CHAR(:OLD.invoice_id));
  l_old := CASE WHEN INSERTING THEN NULL ELSE
    'invoice_no=' || :OLD.invoice_no ||
    ';transaction_type=' || :OLD.transaction_type ||
    ';customer_id=' || NVL(TO_CHAR(:OLD.customer_id), 'NULL') ||
    ';country_id=' || TO_CHAR(:OLD.country_id)
  END;
  l_new := CASE WHEN DELETING THEN NULL ELSE
    'invoice_no=' || :NEW.invoice_no ||
    ';transaction_type=' || :NEW.transaction_type ||
    ';customer_id=' || NVL(TO_CHAR(:NEW.customer_id), 'NULL') ||
    ';country_id=' || TO_CHAR(:NEW.country_id)
  END;

  INSERT INTO audit_log (
    table_name, operation_type, record_key, action_result,
    action_message, old_values, new_values
  ) VALUES (
    'INVOICE', l_operation, l_key, 'ALLOWED',
    'Row change completed.', l_old, l_new
  );
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END;
/

SHOW ERRORS TRIGGER trg_invoice_audit
