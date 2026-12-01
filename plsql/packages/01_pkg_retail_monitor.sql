-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | PL/SQL validation and loading package
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PACKAGE pkg_retail_monitor AS
  FUNCTION parse_decimal(p_text IN VARCHAR2) RETURN NUMBER DETERMINISTIC;
  PROCEDURE validate_batch(p_batch_id IN NUMBER);
  PROCEDURE load_valid_rows(p_batch_id IN NUMBER);
  PROCEDURE process_batch(p_batch_id IN NUMBER);
  PROCEDURE print_batch_summary(p_batch_id IN NUMBER);

  FUNCTION cancellation_rate(
    p_date_from IN DATE DEFAULT NULL,
    p_date_to   IN DATE DEFAULT NULL
  ) RETURN NUMBER;

  FUNCTION invoice_total(p_invoice_no IN VARCHAR2) RETURN NUMBER;
  FUNCTION customer_net_value(p_customer_id IN NUMBER) RETURN NUMBER;
END pkg_retail_monitor;
/

SHOW ERRORS PACKAGE pkg_retail_monitor

CREATE OR REPLACE PACKAGE BODY pkg_retail_monitor AS
  FUNCTION parse_decimal(p_text IN VARCHAR2) RETURN NUMBER DETERMINISTIC IS
  BEGIN
    IF TRIM(p_text) IS NULL THEN
      RAISE_APPLICATION_ERROR(-20002, 'A decimal value is required.');
    END IF;
    RETURN TO_NUMBER(
      TRIM(p_text),
      'FM9999999999999999990D999999999999999999',
      'NLS_NUMERIC_CHARACTERS=''.,'''
    );
  EXCEPTION
    WHEN VALUE_ERROR THEN
      RAISE_APPLICATION_ERROR(-20003, 'Invalid decimal value: ' || SUBSTR(p_text, 1, 40));
  END parse_decimal;

  PROCEDURE log_step(
    p_batch_id IN NUMBER,
    p_step_name IN VARCHAR2,
    p_count IN NUMBER,
    p_notes IN VARCHAR2 DEFAULT NULL
  ) IS
  BEGIN
    INSERT INTO etl_cleaning_log (
      batch_id, step_name, affected_row_count, notes
    ) VALUES (
      p_batch_id, p_step_name, p_count, p_notes
    );
  END log_step;

  PROCEDURE assert_batch_exists(p_batch_id IN NUMBER) IS
    l_count NUMBER;
  BEGIN
    SELECT COUNT(*) INTO l_count
    FROM load_batch
    WHERE batch_id = p_batch_id;

    IF l_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20001, 'Load batch does not exist: ' || p_batch_id);
    END IF;
  END assert_batch_exists;

  PROCEDURE validate_batch(p_batch_id IN NUMBER) IS
    l_count NUMBER;
  BEGIN
    assert_batch_exists(p_batch_id);

    UPDATE load_batch
    SET status = 'PROCESSING', error_message = NULL
    WHERE batch_id = p_batch_id;

    DELETE FROM etl_cleaning_log WHERE batch_id = p_batch_id;
    DELETE FROM data_quality_issue
    WHERE stage_row_id IN (
      SELECT stage_row_id
      FROM stg_retail_transaction
      WHERE batch_id = p_batch_id
    );

    UPDATE stg_retail_transaction
    SET row_status = 'NEW', issue_count = 0
    WHERE batch_id = p_batch_id;

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'MISSING_INVOICE_NO',
           'Invoice number is required.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND TRIM(invoice_no_text) IS NULL;
    log_step(p_batch_id, 'missing invoice number', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'MISSING_STOCK_CODE',
           'Stock code is required.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND TRIM(stock_code_text) IS NULL;
    log_step(p_batch_id, 'missing stock code', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'MISSING_DESCRIPTION',
           'Product description is required for the product table.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND TRIM(description_text) IS NULL;
    log_step(p_batch_id, 'missing description', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'MISSING_COUNTRY',
           'Country is required for each invoice.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND TRIM(country_text) IS NULL;
    log_step(p_batch_id, 'missing country', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'MISSING_CUSTOMER_ID',
           'Customer ID is absent; invoice will remain anonymous.', 'WARNING'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND TRIM(customer_id_text) IS NULL;
    log_step(p_batch_id, 'missing customer id', SQL%ROWCOUNT,
             'Warning only: null customer IDs remain null.');

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'INVALID_QUANTITY',
           'Quantity is not a valid number.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND (
        TRIM(quantity_text) IS NULL OR
        NOT REGEXP_LIKE(TRIM(quantity_text), '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$')
      );
    log_step(p_batch_id, 'invalid quantity', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'INVALID_UNIT_PRICE',
           'Unit price is not a valid number.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND (
        TRIM(unit_price_text) IS NULL OR
        NOT REGEXP_LIKE(TRIM(unit_price_text), '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$')
      );
    log_step(p_batch_id, 'invalid unit price', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'INVALID_CUSTOMER_ID',
           'Customer ID must be a positive whole number when supplied.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND TRIM(customer_id_text) IS NOT NULL
      AND NOT REGEXP_LIKE(TRIM(customer_id_text), '^[0-9]+$');
    log_step(p_batch_id, 'invalid customer id', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'INVALID_INVOICE_DATE',
           'Invoice date must match YYYY-MM-DD HH24:MI:SS.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND (
        TRIM(invoice_date_text) IS NULL OR
        VALIDATE_CONVERSION(
          TRIM(invoice_date_text) AS TIMESTAMP,
          'YYYY-MM-DD HH24:MI:SS'
        ) = 0
      );
    log_step(p_batch_id, 'invalid invoice date', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'NONPOSITIVE_UNIT_PRICE',
           'Unit price must be greater than zero.', 'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND REGEXP_LIKE(TRIM(unit_price_text), '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$')
      AND parse_decimal(unit_price_text) <= 0;
    log_step(p_batch_id, 'nonpositive unit price', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'QUANTITY_DIRECTION_MISMATCH',
           'Sales require positive quantity; C-prefixed cancellations require negative quantity.',
           'ERROR'
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id
      AND REGEXP_LIKE(TRIM(quantity_text), '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)$')
      AND (
        (UPPER(TRIM(invoice_no_text)) LIKE 'C%' AND
         parse_decimal(quantity_text) >= 0)
        OR
        (UPPER(TRIM(invoice_no_text)) NOT LIKE 'C%' AND
         parse_decimal(quantity_text) <= 0)
      );
    log_step(p_batch_id, 'quantity direction mismatch', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT stage_row_id, 'EXACT_DUPLICATE',
           'Exact duplicate after the first occurrence in this batch.', 'WARNING'
    FROM (
      SELECT s.stage_row_id,
             ROW_NUMBER() OVER (
               PARTITION BY NVL(s.invoice_no_text, CHR(0)),
                            NVL(s.stock_code_text, CHR(0)),
                            NVL(s.description_text, CHR(0)),
                            NVL(s.quantity_text, CHR(0)),
                            NVL(s.invoice_date_text, CHR(0)),
                            NVL(s.unit_price_text, CHR(0)),
                            NVL(s.customer_id_text, CHR(0)),
                            NVL(s.country_text, CHR(0))
               ORDER BY s.source_row_number, s.stage_row_id
             ) AS duplicate_rank
      FROM stg_retail_transaction s
      WHERE s.batch_id = p_batch_id
    ) ranked
    WHERE duplicate_rank > 1;
    log_step(p_batch_id, 'exact duplicate rows', SQL%ROWCOUNT,
             'First occurrence retained; later exact copies are not loaded.');

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT s.stage_row_id, 'INCONSISTENT_INVOICE_CUSTOMER',
           'The same invoice has more than one customer value.', 'ERROR'
    FROM stg_retail_transaction s
    JOIN (
      SELECT invoice_no_text
      FROM stg_retail_transaction
      WHERE batch_id = p_batch_id
      GROUP BY invoice_no_text
      HAVING COUNT(DISTINCT NVL(TRIM(customer_id_text), '#NULL#')) > 1
    ) bad ON bad.invoice_no_text = s.invoice_no_text
    WHERE s.batch_id = p_batch_id;
    log_step(p_batch_id, 'inconsistent invoice customer', SQL%ROWCOUNT);

    INSERT INTO data_quality_issue (
      stage_row_id, issue_code, issue_message, severity
    )
    SELECT s.stage_row_id, 'INCONSISTENT_INVOICE_COUNTRY',
           'The same invoice has more than one country.', 'ERROR'
    FROM stg_retail_transaction s
    JOIN (
      SELECT invoice_no_text
      FROM stg_retail_transaction
      WHERE batch_id = p_batch_id
      GROUP BY invoice_no_text
      HAVING COUNT(DISTINCT NVL(TRIM(country_text), '#NULL#')) > 1
    ) bad ON bad.invoice_no_text = s.invoice_no_text
    WHERE s.batch_id = p_batch_id;
    log_step(p_batch_id, 'inconsistent invoice country', SQL%ROWCOUNT);

    UPDATE stg_retail_transaction s
    SET issue_count = (
          SELECT COUNT(*)
          FROM data_quality_issue dqi
          WHERE dqi.stage_row_id = s.stage_row_id
        ),
        row_status = CASE
          WHEN EXISTS (
            SELECT 1 FROM data_quality_issue dqi
            WHERE dqi.stage_row_id = s.stage_row_id
              AND dqi.severity = 'ERROR'
          ) THEN 'REJECTED'
          WHEN EXISTS (
            SELECT 1 FROM data_quality_issue dqi
            WHERE dqi.stage_row_id = s.stage_row_id
              AND dqi.issue_code = 'EXACT_DUPLICATE'
          ) THEN 'DUPLICATE'
          ELSE 'VALID'
        END
    WHERE s.batch_id = p_batch_id;

    SELECT COUNT(*) INTO l_count
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id AND row_status = 'VALID';
    log_step(p_batch_id, 'valid rows after cleaning', l_count);

    SELECT COUNT(*) INTO l_count
    FROM stg_retail_transaction
    WHERE batch_id = p_batch_id AND row_status = 'REJECTED';
    log_step(p_batch_id, 'rejected rows after cleaning', l_count);
  END validate_batch;

  PROCEDURE load_valid_rows(p_batch_id IN NUMBER) IS
    l_count NUMBER;
    CURSOR c_invoice_items(cp_batch_id IN NUMBER) IS
      SELECT i.invoice_id,
             p.product_id,
             parse_decimal(s.quantity_text) AS quantity,
             parse_decimal(s.unit_price_text) AS unit_price,
             s.source_row_number
      FROM stg_retail_transaction s
      JOIN invoice i ON i.invoice_no = TRIM(s.invoice_no_text)
      JOIN product p ON p.stock_code = TRIM(s.stock_code_text)
      WHERE s.batch_id = cp_batch_id
        AND s.row_status = 'VALID'
        AND NOT EXISTS (
          SELECT 1
          FROM invoice_item existing_item
          WHERE existing_item.invoice_id = i.invoice_id
            AND existing_item.source_row_number = s.source_row_number
        )
      ORDER BY s.source_row_number;
    TYPE t_invoice_id_list IS TABLE OF invoice_item.invoice_id%TYPE INDEX BY PLS_INTEGER;
    TYPE t_product_id_list IS TABLE OF invoice_item.product_id%TYPE INDEX BY PLS_INTEGER;
    TYPE t_quantity_list IS TABLE OF invoice_item.quantity%TYPE INDEX BY PLS_INTEGER;
    TYPE t_price_list IS TABLE OF invoice_item.unit_price%TYPE INDEX BY PLS_INTEGER;
    TYPE t_source_row_list IS TABLE OF invoice_item.source_row_number%TYPE INDEX BY PLS_INTEGER;
    l_invoice_ids  t_invoice_id_list;
    l_product_ids  t_product_id_list;
    l_quantities   t_quantity_list;
    l_prices       t_price_list;
    l_source_rows  t_source_row_list;
    l_inserted     PLS_INTEGER := 0;
  BEGIN
    assert_batch_exists(p_batch_id);

    MERGE INTO country target
    USING (
      SELECT DISTINCT TRIM(country_text) AS country_name
      FROM stg_retail_transaction
      WHERE batch_id = p_batch_id AND row_status = 'VALID'
    ) source
    ON (target.country_name = source.country_name)
    WHEN NOT MATCHED THEN
      INSERT (country_name) VALUES (source.country_name);
    log_step(p_batch_id, 'countries merged', SQL%ROWCOUNT);

    MERGE INTO customer target
    USING (
      SELECT DISTINCT TO_NUMBER(TRIM(customer_id_text)) AS customer_id
      FROM stg_retail_transaction
      WHERE batch_id = p_batch_id
        AND row_status = 'VALID'
        AND TRIM(customer_id_text) IS NOT NULL
    ) source
    ON (target.customer_id = source.customer_id)
    WHEN NOT MATCHED THEN
      INSERT (customer_id) VALUES (source.customer_id);
    log_step(p_batch_id, 'customers merged', SQL%ROWCOUNT);

    MERGE INTO product target
    USING (
      SELECT TRIM(stock_code_text) AS stock_code,
             MAX(TRIM(description_text)) AS description
      FROM stg_retail_transaction
      WHERE batch_id = p_batch_id AND row_status = 'VALID'
      GROUP BY TRIM(stock_code_text)
    ) source
    ON (target.stock_code = source.stock_code)
    WHEN NOT MATCHED THEN
      INSERT (stock_code, description)
      VALUES (source.stock_code, source.description);
    log_step(p_batch_id, 'products merged', SQL%ROWCOUNT,
             'One deterministic description is stored per stock code.');

    MERGE INTO invoice target
    USING (
      SELECT TRIM(s.invoice_no_text) AS invoice_no,
             MAX(TO_TIMESTAMP(
               TRIM(s.invoice_date_text), 'YYYY-MM-DD HH24:MI:SS'
             )) AS invoice_date,
             MAX(CASE
               WHEN TRIM(s.customer_id_text) IS NOT NULL
               THEN TO_NUMBER(TRIM(s.customer_id_text))
             END) AS customer_id,
             MAX(c.country_id) AS country_id,
             CASE
               WHEN UPPER(TRIM(s.invoice_no_text)) LIKE 'C%'
               THEN 'CANCELLATION'
               ELSE 'SALE'
             END AS transaction_type
      FROM stg_retail_transaction s
      JOIN country c ON c.country_name = TRIM(s.country_text)
      WHERE s.batch_id = p_batch_id AND s.row_status = 'VALID'
      GROUP BY TRIM(s.invoice_no_text),
               CASE
                 WHEN UPPER(TRIM(s.invoice_no_text)) LIKE 'C%'
                 THEN 'CANCELLATION'
                 ELSE 'SALE'
               END
    ) source
    ON (target.invoice_no = source.invoice_no)
    WHEN NOT MATCHED THEN
      INSERT (
        invoice_no, invoice_date, customer_id, country_id,
        transaction_type, source_batch_id
      ) VALUES (
        source.invoice_no, source.invoice_date, source.customer_id, source.country_id,
        source.transaction_type, p_batch_id
      );
    log_step(p_batch_id, 'invoices merged', SQL%ROWCOUNT);

    OPEN c_invoice_items(p_batch_id);
    LOOP
      FETCH c_invoice_items BULK COLLECT INTO
        l_invoice_ids, l_product_ids, l_quantities, l_prices, l_source_rows
      LIMIT 200;
      EXIT WHEN l_invoice_ids.COUNT = 0;

      FORALL idx IN 1 .. l_invoice_ids.COUNT
        INSERT INTO invoice_item (
          invoice_id, product_id, quantity, unit_price, source_row_number
        ) VALUES (
          l_invoice_ids(idx), l_product_ids(idx), l_quantities(idx),
          l_prices(idx), l_source_rows(idx)
        );
      l_inserted := l_inserted + SQL%ROWCOUNT;
    END LOOP;
    CLOSE c_invoice_items;
    log_step(p_batch_id, 'invoice items inserted', l_inserted,
             'Explicit cursor fetched in batches of 200; FORALL inserted each batch.');

    UPDATE stg_retail_transaction
    SET row_status = 'LOADED'
    WHERE batch_id = p_batch_id AND row_status = 'VALID';
    l_count := SQL%ROWCOUNT;
    log_step(p_batch_id, 'staging rows marked loaded', l_count);

    UPDATE load_batch
    SET status = 'PROCESSED', load_completed_at = SYSTIMESTAMP
    WHERE batch_id = p_batch_id;
  EXCEPTION
    WHEN OTHERS THEN
      IF c_invoice_items%ISOPEN THEN
        CLOSE c_invoice_items;
      END IF;
      RAISE_APPLICATION_ERROR(-20102, 'Loading valid rows failed: ' || SQLERRM);
  END load_valid_rows;

  PROCEDURE process_batch(p_batch_id IN NUMBER) IS
    l_error_message VARCHAR2(1000);
  BEGIN
    pkg_retail_security.begin_system_action;
    SAVEPOINT before_batch_processing;
    validate_batch(p_batch_id);
    load_valid_rows(p_batch_id);
    pkg_retail_security.end_system_action;
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      l_error_message := SUBSTR(SQLERRM, 1, 1000);
      pkg_retail_security.end_system_action;
      ROLLBACK TO before_batch_processing;
      UPDATE load_batch
      SET status = 'FAILED',
          load_completed_at = SYSTIMESTAMP,
          error_message = l_error_message
      WHERE batch_id = p_batch_id;
      COMMIT;
      RAISE;
  END process_batch;

  PROCEDURE print_batch_summary(p_batch_id IN NUMBER) IS
    CURSOR c_status(cp_batch_id IN NUMBER) IS
      SELECT row_status, COUNT(*) AS row_count
      FROM stg_retail_transaction
      WHERE batch_id = cp_batch_id
      GROUP BY row_status
      ORDER BY row_status;
    CURSOR c_issues(cp_batch_id IN NUMBER) IS
      SELECT dqi.issue_code, dqi.severity, COUNT(*) AS issue_count
      FROM data_quality_issue dqi
      JOIN stg_retail_transaction s ON s.stage_row_id = dqi.stage_row_id
      WHERE s.batch_id = cp_batch_id
      GROUP BY dqi.issue_code, dqi.severity
      ORDER BY dqi.severity, dqi.issue_code;
    l_status c_status%ROWTYPE;
    l_issue  c_issues%ROWTYPE;
  BEGIN
    assert_batch_exists(p_batch_id);
    DBMS_OUTPUT.PUT_LINE('Batch ' || p_batch_id || ' staging summary');
    OPEN c_status(p_batch_id);
    LOOP
      FETCH c_status INTO l_status;
      EXIT WHEN c_status%NOTFOUND;
      DBMS_OUTPUT.PUT_LINE(
        RPAD(l_status.row_status, 12) || TO_CHAR(l_status.row_count, 'FM999G999G999')
      );
    END LOOP;
    CLOSE c_status;

    DBMS_OUTPUT.PUT_LINE('Issue summary');
    OPEN c_issues(p_batch_id);
    LOOP
      FETCH c_issues INTO l_issue;
      EXIT WHEN c_issues%NOTFOUND;
      DBMS_OUTPUT.PUT_LINE(
        RPAD(l_issue.severity || ' ' || l_issue.issue_code, 45) ||
        TO_CHAR(l_issue.issue_count, 'FM999G999G999')
      );
    END LOOP;
    CLOSE c_issues;
  EXCEPTION
    WHEN OTHERS THEN
      IF c_status%ISOPEN THEN CLOSE c_status; END IF;
      IF c_issues%ISOPEN THEN CLOSE c_issues; END IF;
      RAISE_APPLICATION_ERROR(-20103, 'Printing the batch summary failed: ' || SQLERRM);
  END print_batch_summary;

  FUNCTION cancellation_rate(
    p_date_from IN DATE DEFAULT NULL,
    p_date_to   IN DATE DEFAULT NULL
  ) RETURN NUMBER IS
    l_total_count NUMBER;
    l_cancel_count NUMBER;
  BEGIN
    IF p_date_from IS NOT NULL AND p_date_to IS NOT NULL AND p_date_from > p_date_to THEN
      RAISE_APPLICATION_ERROR(-20004, 'The start date must not be later than the end date.');
    END IF;
    SELECT COUNT(*),
           SUM(CASE WHEN transaction_type = 'CANCELLATION' THEN 1 ELSE 0 END)
    INTO l_total_count, l_cancel_count
    FROM invoice
    WHERE (p_date_from IS NULL OR invoice_date >= p_date_from)
      AND (p_date_to IS NULL OR invoice_date < p_date_to + 1);

    IF l_total_count = 0 THEN
      RETURN 0;
    END IF;
    RETURN ROUND((l_cancel_count / l_total_count) * 100, 2);
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END cancellation_rate;

  FUNCTION invoice_total(p_invoice_no IN VARCHAR2) RETURN NUMBER IS
    l_total NUMBER;
  BEGIN
    IF TRIM(p_invoice_no) IS NULL THEN
      RAISE_APPLICATION_ERROR(-20005, 'Invoice number is required.');
    END IF;

    SELECT SUM(line_amount)
    INTO l_total
    FROM vw_transaction_detail
    WHERE invoice_no = TRIM(p_invoice_no);

    IF l_total IS NULL THEN
      RAISE_APPLICATION_ERROR(-20006, 'Invoice was not found: ' || SUBSTR(p_invoice_no, 1, 40));
    END IF;
    RETURN ROUND(l_total, 2);
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END invoice_total;

  FUNCTION customer_net_value(p_customer_id IN NUMBER) RETURN NUMBER IS
    l_customer_count PLS_INTEGER;
    l_total NUMBER;
  BEGIN
    IF p_customer_id IS NULL OR p_customer_id <= 0 THEN
      RAISE_APPLICATION_ERROR(-20007, 'A positive customer ID is required.');
    END IF;

    SELECT COUNT(*) INTO l_customer_count
    FROM customer
    WHERE customer_id = p_customer_id;
    IF l_customer_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20008, 'Customer was not found: ' || p_customer_id);
    END IF;

    SELECT NVL(SUM(line_amount), 0)
    INTO l_total
    FROM vw_transaction_detail
    WHERE customer_id = p_customer_id;
    RETURN ROUND(l_total, 2);
  EXCEPTION
    WHEN OTHERS THEN
      RAISE;
  END customer_net_value;
END pkg_retail_monitor;
/

SHOW ERRORS PACKAGE BODY pkg_retail_monitor
