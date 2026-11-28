-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | CASCADE, SET NULL, and NO ACTION tests
SET SERVEROUTPUT ON
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  l_batch_id   load_batch.batch_id%TYPE;
  l_country_id country.country_id%TYPE;
  l_product_id product.product_id%TYPE;
  l_invoice_id invoice.invoice_id%TYPE;
  l_count      NUMBER;
BEGIN
  SAVEPOINT before_referential_tests;

  INSERT INTO load_batch (source_file_name, source_row_count, status)
  VALUES ('__referential_test__.csv', 1, 'PROCESSED')
  RETURNING batch_id INTO l_batch_id;

  INSERT INTO country (country_name)
  VALUES ('__RCM_REF_TEST_COUNTRY__')
  RETURNING country_id INTO l_country_id;

  INSERT INTO customer (customer_id) VALUES (99999999);

  INSERT INTO product (stock_code, description)
  VALUES ('__RCM_REF_TEST_PRODUCT__', 'Referential action test product')
  RETURNING product_id INTO l_product_id;

  INSERT INTO invoice (
    invoice_no, invoice_date, customer_id, country_id,
    transaction_type, source_batch_id
  ) VALUES (
    'RCMTEST999', SYSTIMESTAMP, 99999999, l_country_id,
    'SALE', l_batch_id
  ) RETURNING invoice_id INTO l_invoice_id;

  INSERT INTO invoice_item (
    invoice_id, product_id, quantity, unit_price, source_row_number
  ) VALUES (
    l_invoice_id, l_product_id, 1, 10, 2
  );

  DELETE FROM customer WHERE customer_id = 99999999;
  SELECT COUNT(*) INTO l_count
  FROM invoice
  WHERE invoice_id = l_invoice_id AND customer_id IS NULL;
  IF l_count = 1 THEN
    DBMS_OUTPUT.PUT_LINE('PASS ON DELETE SET NULL preserved invoice.');
  ELSE
    RAISE_APPLICATION_ERROR(-20101, 'SET NULL test failed.');
  END IF;

  BEGIN
    DELETE FROM country WHERE country_id = l_country_id;
    RAISE_APPLICATION_ERROR(-20102, 'Country NO ACTION test failed.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -2292 THEN
        DBMS_OUTPUT.PUT_LINE('PASS country NO ACTION blocked parent deletion.');
      ELSE
        RAISE;
      END IF;
  END;

  BEGIN
    DELETE FROM product WHERE product_id = l_product_id;
    RAISE_APPLICATION_ERROR(-20103, 'Product NO ACTION test failed.');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -2292 THEN
        DBMS_OUTPUT.PUT_LINE('PASS product NO ACTION blocked parent deletion.');
      ELSE
        RAISE;
      END IF;
  END;

  DELETE FROM invoice WHERE invoice_id = l_invoice_id;
  SELECT COUNT(*) INTO l_count
  FROM invoice_item
  WHERE invoice_id = l_invoice_id;
  IF l_count = 0 THEN
    DBMS_OUTPUT.PUT_LINE('PASS ON DELETE CASCADE removed invoice lines.');
  ELSE
    RAISE_APPLICATION_ERROR(-20104, 'CASCADE test failed.');
  END IF;

  ROLLBACK TO before_referential_tests;
  DBMS_OUTPUT.PUT_LINE('Referential test data rolled back.');
END;
/
