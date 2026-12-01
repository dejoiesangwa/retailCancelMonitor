-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase V IN, OUT and IN OUT procedure
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PROCEDURE prc_update_product_description(
  p_stock_code      IN product.stock_code%TYPE,
  p_description     IN OUT product.description%TYPE,
  p_updated_rows    OUT PLS_INTEGER
) AUTHID DEFINER IS
BEGIN
  IF TRIM(p_stock_code) IS NULL THEN
    RAISE_APPLICATION_ERROR(-20303, 'Stock code is required.');
  END IF;
  IF TRIM(p_description) IS NULL THEN
    RAISE_APPLICATION_ERROR(-20304, 'Product description is required.');
  END IF;

  p_description := UPPER(TRIM(p_description));
  UPDATE product
  SET description = p_description
  WHERE stock_code = TRIM(p_stock_code);
  p_updated_rows := SQL%ROWCOUNT;

  IF p_updated_rows = 0 THEN
    RAISE_APPLICATION_ERROR(-20305, 'Product was not found: ' || p_stock_code);
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    p_updated_rows := 0;
    RAISE;
END prc_update_product_description;
/

SHOW ERRORS PROCEDURE prc_update_product_description
