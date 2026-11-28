-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Expected constraint failures
SET SERVEROUTPUT ON
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  PROCEDURE show_expected(p_test IN VARCHAR2, p_code IN NUMBER, p_message IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('PASS ' || p_test || ': ' || p_code || ' ' || p_message);
  END;
BEGIN
  SAVEPOINT before_constraint_tests;

  BEGIN
    INSERT INTO country (country_name) VALUES (NULL);
    DBMS_OUTPUT.PUT_LINE('FAIL named NOT NULL constraint did not reject NULL');
  EXCEPTION
    WHEN OTHERS THEN show_expected('named NOT NULL', SQLCODE, SQLERRM);
  END;

  INSERT INTO country (country_name) VALUES ('__RCM_TEST_COUNTRY__');
  BEGIN
    INSERT INTO country (country_name) VALUES ('__RCM_TEST_COUNTRY__');
    DBMS_OUTPUT.PUT_LINE('FAIL unique constraint did not reject duplicate country');
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN show_expected('unique country', SQLCODE, SQLERRM);
  END;

  BEGIN
    INSERT INTO customer (customer_id) VALUES (-1);
    DBMS_OUTPUT.PUT_LINE('FAIL check constraint did not reject negative customer ID');
  EXCEPTION
    WHEN OTHERS THEN show_expected('customer check', SQLCODE, SQLERRM);
  END;

  BEGIN
    INSERT INTO invoice_item (
      invoice_id, product_id, quantity, unit_price, source_row_number
    ) VALUES (
      -999999, -999999, 1, 1, 2
    );
    DBMS_OUTPUT.PUT_LINE('FAIL foreign key did not reject missing parents');
  EXCEPTION
    WHEN OTHERS THEN show_expected('foreign key', SQLCODE, SQLERRM);
  END;

  ROLLBACK TO before_constraint_tests;
  DBMS_OUTPUT.PUT_LINE('Constraint test data rolled back.');
END;
/
