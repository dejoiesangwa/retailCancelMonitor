-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI simple security trigger
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE TRIGGER trg_product_access_guard
BEFORE INSERT OR UPDATE OR DELETE ON product
FOR EACH ROW
DECLARE
  l_operation product.stock_code%TYPE;
  l_key       product.stock_code%TYPE;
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
  l_key := NVL(:NEW.stock_code, :OLD.stock_code);

  IF pkg_retail_security.is_restricted_day() = 1 THEN
    l_message := 'PRODUCT ' || l_operation ||
      ' is denied on weekdays and registered public holidays.';
    pkg_retail_security.log_attempt(
      'PRODUCT', l_operation, 'stock_code=' || NVL(l_key, 'UNKNOWN'), 'DENIED', l_message
    );
    RAISE_APPLICATION_ERROR(-20060, l_message);
  END IF;

  pkg_retail_security.log_attempt(
    'PRODUCT', l_operation, 'stock_code=' || NVL(l_key, 'UNKNOWN'),
    'ALLOWED', 'Weekend action allowed by the retail calendar rule.'
  );
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END;
/

SHOW ERRORS TRIGGER trg_product_access_guard
