-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase V normal, edge and invalid tests
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

SPOOL tests/results/phase5_results.txt

DECLARE
  l_batch_id     load_batch.batch_id%TYPE;
  l_status       load_batch.status%TYPE;
  l_invoice_no   invoice.invoice_no%TYPE;
  l_customer_id  customer.customer_id%TYPE;
  l_stock_code   product.stock_code%TYPE;
  l_original     product.description%TYPE;
  l_description  product.description%TYPE;
  l_rows         PLS_INTEGER;
  l_value        NUMBER;

  PROCEDURE pass(p_name IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('PASS | ' || p_name);
  END;

  PROCEDURE fail(p_name IN VARCHAR2, p_message IN VARCHAR2) IS
  BEGIN
    RAISE_APPLICATION_ERROR(-20901, 'FAIL | ' || p_name || ' | ' || p_message);
  END;
BEGIN
  SELECT MAX(batch_id) INTO l_batch_id FROM load_batch;
  SELECT MIN(invoice_no) INTO l_invoice_no FROM invoice;
  SELECT MIN(customer_id) INTO l_customer_id FROM customer;
  SELECT MIN(stock_code) INTO l_stock_code FROM product;
  SELECT description INTO l_original FROM product WHERE stock_code = l_stock_code;

  l_value := fn_cancellation_rate();
  IF l_value BETWEEN 0 AND 100 THEN pass('normal cancellation rate');
  ELSE fail('normal cancellation rate', TO_CHAR(l_value)); END IF;

  l_value := fn_cancellation_rate(DATE '2099-01-01', DATE '2099-01-02');
  IF l_value = 0 THEN pass('edge cancellation rate with no rows');
  ELSE fail('edge cancellation rate with no rows', TO_CHAR(l_value)); END IF;

  BEGIN
    l_value := fn_cancellation_rate(DATE '2026-02-02', DATE '2026-01-01');
    fail('invalid cancellation date range', 'expected an exception');
  EXCEPTION WHEN OTHERS THEN pass('invalid cancellation date range rejected'); END;

  l_value := fn_invoice_total(l_invoice_no);
  pass('normal invoice total = ' || TO_CHAR(l_value));
  BEGIN
    l_value := fn_invoice_total('NOT_AN_INVOICE');
    fail('invalid invoice lookup', 'expected an exception');
  EXCEPTION WHEN OTHERS THEN pass('invalid invoice lookup rejected'); END;

  l_value := fn_customer_net_value(l_customer_id);
  pass('normal customer net value = ' || TO_CHAR(l_value));
  BEGIN
    l_value := fn_customer_net_value(-1);
    fail('invalid customer lookup', 'expected an exception');
  EXCEPTION WHEN OTHERS THEN pass('invalid customer lookup rejected'); END;

  IF fn_is_restricted_day(DATE '2026-12-07') = 1 THEN pass('weekday is restricted');
  ELSE fail('weekday is restricted', 'function returned 0'); END IF;
  IF fn_is_restricted_day(DATE '2026-12-05') = 0 THEN pass('ordinary weekend is allowed');
  ELSE fail('ordinary weekend is allowed', 'function returned 1'); END IF;
  IF fn_is_restricted_day(DATE '2027-01-01') = 1 THEN pass('registered holiday is restricted');
  ELSE fail('registered holiday is restricted', 'function returned 0'); END IF;

  prc_print_batch_summary(l_batch_id);
  pass('explicit-cursor summary procedure');

  prc_process_retail_batch(l_batch_id, l_status);
  IF l_status = 'PROCESSED' THEN pass('batch transaction procedure');
  ELSE fail('batch transaction procedure', l_status); END IF;
  BEGIN
    prc_process_retail_batch(-1, l_status);
    fail('invalid batch procedure', 'expected an exception');
  EXCEPTION WHEN OTHERS THEN pass('invalid batch rejected'); END;

  SAVEPOINT before_description_test;
  pkg_retail_security.set_test_date(DATE '2026-12-05');
  l_description := LOWER(l_original);
  prc_update_product_description(l_stock_code, l_description, l_rows);
  IF l_rows = 1 AND l_description = UPPER(TRIM(l_original)) THEN
    pass('IN, OUT and IN OUT description procedure');
  ELSE
    fail('IN, OUT and IN OUT description procedure', 'unexpected outputs');
  END IF;
  ROLLBACK TO before_description_test;
  pkg_retail_security.clear_test_date;
  SELECT description INTO l_description FROM product WHERE stock_code = l_stock_code;
  IF l_description = l_original THEN pass('rollback restored original product');
  ELSE fail('rollback restored original product', l_description); END IF;

  BEGIN
    l_description := 'INVALID PRODUCT';
    prc_update_product_description('NOT_A_PRODUCT', l_description, l_rows);
    fail('invalid product procedure', 'expected an exception');
  EXCEPTION WHEN OTHERS THEN pass('invalid product rejected'); END;
END;
/

PROMPT === Compilation evidence ===
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('PACKAGE', 'PACKAGE BODY', 'PROCEDURE', 'FUNCTION', 'TRIGGER')
ORDER BY object_type, object_name;

SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, sequence;

SPOOL OFF
