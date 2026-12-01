-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase IV: Views
SET ECHO ON
SET FEEDBACK ON
SET VERIFY ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE VIEW vw_transaction_detail AS
SELECT i.invoice_id,
       i.invoice_no,
       i.invoice_date,
       i.transaction_type,
       i.customer_id,
       c.country_name,
       p.stock_code,
       p.description,
       ii.quantity,
       ii.unit_price,
       ii.line_amount,
       CASE
         WHEN i.transaction_type = 'SALE' THEN ii.line_amount
         ELSE 0
       END AS sales_value,
       CASE
         WHEN i.transaction_type = 'CANCELLATION' THEN ABS(ii.line_amount)
         ELSE 0
       END AS cancellation_value
FROM invoice i
JOIN country c ON c.country_id = i.country_id
JOIN invoice_item ii ON ii.invoice_id = i.invoice_id
JOIN product p ON p.product_id = ii.product_id;

COMMENT ON TABLE vw_transaction_detail IS
  'Reporting view combining normalized invoice, country, product, and line data.';

CREATE OR REPLACE VIEW vw_daily_sales_summary AS
SELECT TRUNC(invoice_date) AS transaction_day,
       country_name,
       COUNT(DISTINCT CASE WHEN transaction_type = 'SALE' THEN invoice_no END)
         AS sale_invoice_count,
       COUNT(DISTINCT CASE WHEN transaction_type = 'CANCELLATION' THEN invoice_no END)
         AS cancellation_invoice_count,
       SUM(sales_value) AS gross_sales_value,
       SUM(cancellation_value) AS cancellation_value,
       SUM(line_amount) AS signed_net_value
FROM vw_transaction_detail
GROUP BY TRUNC(invoice_date), country_name;

COMMENT ON TABLE vw_daily_sales_summary IS
  'Daily country summary separating gross sales, cancellation value, and signed net.';

CREATE OR REPLACE VIEW vw_customer_invoice_masked AS
SELECT invoice_no,
       invoice_date,
       transaction_type,
       CASE
         WHEN customer_id IS NULL THEN 'ANONYMOUS'
         ELSE '***' || SUBSTR(TO_CHAR(customer_id), -2)
       END AS masked_customer_id,
       country_name,
       SUM(quantity) AS total_quantity,
       SUM(line_amount) AS signed_invoice_value
FROM vw_transaction_detail
GROUP BY invoice_no,
         invoice_date,
         transaction_type,
         CASE
           WHEN customer_id IS NULL THEN 'ANONYMOUS'
           ELSE '***' || SUBSTR(TO_CHAR(customer_id), -2)
         END,
         country_name;

COMMENT ON TABLE vw_customer_invoice_masked IS
  'Protected invoice view that masks customer identifiers and omits internal keys.';

CREATE OR REPLACE VIEW vw_data_quality_summary AS
SELECT lb.batch_id,
       lb.source_file_name,
       lb.status AS batch_status,
       dqi.issue_code,
       dqi.severity,
       COUNT(*) AS issue_count
FROM load_batch lb
JOIN stg_retail_transaction stg ON stg.batch_id = lb.batch_id
JOIN data_quality_issue dqi ON dqi.stage_row_id = stg.stage_row_id
GROUP BY lb.batch_id,
         lb.source_file_name,
         lb.status,
         dqi.issue_code,
         dqi.severity;

COMMENT ON TABLE vw_data_quality_summary IS
  'Counted data-quality issues by load batch, code, and severity.';

CREATE OR REPLACE VIEW vw_dashboard_bounds AS
SELECT MIN(TRUNC(invoice_date)) AS min_date,
       MAX(TRUNC(invoice_date)) AS max_date
FROM invoice;

COMMENT ON TABLE vw_dashboard_bounds IS
  'Minimum and maximum transaction dates exposed to the read-only dashboard user.';

CREATE OR REPLACE VIEW vw_dashboard_countries AS
SELECT country_name
FROM country;

COMMENT ON TABLE vw_dashboard_countries IS
  'Country filter values exposed to the read-only dashboard user.';

CREATE OR REPLACE VIEW vw_audit_security_summary AS
SELECT TRUNC(changed_at) AS event_day,
       table_name,
       operation_type,
       action_result,
       COUNT(*) AS attempt_count
FROM audit_log
GROUP BY TRUNC(changed_at), table_name, operation_type, action_result;

COMMENT ON TABLE vw_audit_security_summary IS
  'Allowed and denied database attempts summarized for the security demonstration.';
