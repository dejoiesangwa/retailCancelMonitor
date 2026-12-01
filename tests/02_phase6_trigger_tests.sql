-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI trigger and audit tests
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET LINESIZE 240
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

SPOOL tests/results/phase6_trigger_results.txt

DECLARE
  l_stock_code product.stock_code%TYPE;

  PROCEDURE expect_denied(p_label IN VARCHAR2, p_sql IN VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    RAISE_APPLICATION_ERROR(-20910, 'FAIL | ' || p_label || ' | action was allowed');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20099 AND -20000 THEN
        DBMS_OUTPUT.PUT_LINE('PASS | ' || p_label || ' | ' || SQLERRM);
      ELSE
        RAISE;
      END IF;
  END;
BEGIN
  SELECT MIN(stock_code) INTO l_stock_code FROM product;

  pkg_retail_security.set_test_date(DATE '2026-12-07');
  expect_denied(
    'weekday INSERT denied',
    q'[INSERT INTO product (stock_code, description) VALUES ('PH6_WEEKDAY', 'TEST')]' 
  );
  expect_denied(
    'weekday UPDATE denied',
    'UPDATE product SET description = description WHERE stock_code = ''' ||
      REPLACE(l_stock_code, '''', '''''') || ''''
  );
  expect_denied(
    'weekday DELETE denied',
    'DELETE FROM product WHERE stock_code = ''' ||
      REPLACE(l_stock_code, '''', '''''') || ''''
  );

  pkg_retail_security.set_test_date(DATE '2027-01-01');
  expect_denied(
    'holiday INSERT denied',
    q'[INSERT INTO product (stock_code, description) VALUES ('PH6_HOLIDAY', 'TEST')]' 
  );

  pkg_retail_security.set_test_date(DATE '2026-12-05');
  SAVEPOINT before_weekend_test;
  INSERT INTO product (stock_code, description)
  VALUES ('PH6_WEEKEND', 'WEEKEND TEST PRODUCT');
  DBMS_OUTPUT.PUT_LINE('PASS | weekend INSERT allowed');
  ROLLBACK TO before_weekend_test;
  pkg_retail_security.clear_test_date;
EXCEPTION
  WHEN OTHERS THEN
    pkg_retail_security.clear_test_date;
    RAISE;
END;
/

PROMPT === Every test attempt remains in the autonomous audit log ===
SELECT audit_id,
       table_name,
       operation_type,
       action_result,
       action_message,
       changed_by,
       TO_CHAR(changed_at, 'YYYY-MM-DD HH24:MI:SS') AS changed_at
FROM audit_log
WHERE record_key LIKE 'stock_code=PH6_%'
   OR action_message LIKE 'PRODUCT%denied%'
ORDER BY audit_id;

SPOOL OFF
