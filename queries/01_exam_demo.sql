-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor
-- Retail Cancellation Monitor: short examiner demonstration
SET SERVEROUTPUT ON
SET LINESIZE 220
SET PAGESIZE 100

PROMPT 1. Show the latest batch and counted cleaning outcome.
SELECT batch_id, source_file_name, source_row_count, status
FROM load_batch
ORDER BY batch_id DESC
FETCH FIRST 1 ROW ONLY;

SELECT row_status, COUNT(*) AS row_count
FROM stg_retail_transaction
WHERE batch_id = (SELECT MAX(batch_id) FROM load_batch)
GROUP BY row_status
ORDER BY row_status;

PROMPT 2. Show the innovation's central sales-versus-cancellation result.
SELECT transaction_type,
       COUNT(DISTINCT invoice_no) AS invoices,
       COUNT(*) AS lines,
       ROUND(SUM(ABS(line_amount)), 2) AS absolute_value,
       ROUND(SUM(line_amount), 2) AS signed_value
FROM vw_transaction_detail
GROUP BY transaction_type
ORDER BY transaction_type;

PROMPT 3. Call a PL/SQL function and cursor-based reporting procedure.
SELECT pkg_retail_monitor.cancellation_rate() AS cancellation_invoice_rate_pct
FROM dual;
DECLARE
  l_batch_id load_batch.batch_id%TYPE;
BEGIN
  SELECT MAX(batch_id) INTO l_batch_id FROM load_batch;
  pkg_retail_monitor.print_batch_summary(l_batch_id);
END;
/

PROMPT 4. Show protected reporting and the audit trail.
SELECT * FROM vw_customer_invoice_masked FETCH FIRST 10 ROWS ONLY;
SELECT audit_id, table_name, operation_type, record_key, changed_by, changed_at
FROM audit_log
ORDER BY audit_id DESC
FETCH FIRST 10 ROWS ONLY;
