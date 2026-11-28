-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Post-load validation
SET ECHO ON
SET FEEDBACK ON
SET LINESIZE 220
SET PAGESIZE 100

SELECT batch_id, source_file_name, source_row_count, status,
       load_started_at, load_completed_at
FROM load_batch
ORDER BY batch_id;

SELECT batch_id, row_status, COUNT(*) AS row_count
FROM stg_retail_transaction
GROUP BY batch_id, row_status
ORDER BY batch_id, row_status;

SELECT *
FROM vw_data_quality_summary
ORDER BY batch_id, severity, issue_code;

SELECT 'COUNTRY' AS table_name, COUNT(*) AS row_count FROM country
UNION ALL
SELECT 'CUSTOMER', COUNT(*) FROM customer
UNION ALL
SELECT 'PRODUCT', COUNT(*) FROM product
UNION ALL
SELECT 'INVOICE', COUNT(*) FROM invoice
UNION ALL
SELECT 'INVOICE_ITEM', COUNT(*) FROM invoice_item
ORDER BY 1;

SELECT transaction_type,
       COUNT(DISTINCT invoice_no) AS invoice_count,
       COUNT(*) AS line_count,
       ROUND(SUM(ABS(line_amount)), 2) AS absolute_value,
       ROUND(SUM(line_amount), 2) AS signed_value
FROM vw_transaction_detail
GROUP BY transaction_type
ORDER BY transaction_type;

SELECT pkg_retail_monitor.cancellation_rate() AS cancellation_invoice_rate_pct
FROM dual;
