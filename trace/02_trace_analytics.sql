-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI analytics transaction trace
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET tracefile_identifier = 'RCM_ANALYTICS';
EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => TRUE);

SELECT stock_code,
       description,
       cancellation_value,
       DENSE_RANK() OVER (ORDER BY cancellation_value DESC) AS cancellation_rank
FROM (
  SELECT p.stock_code,
         MAX(p.description) AS description,
         SUM(
           CASE
             WHEN i.transaction_type = 'CANCELLATION'
             THEN ABS(ii.quantity * ii.unit_price)
             ELSE 0
           END
         ) AS cancellation_value
  FROM product p
  JOIN invoice_item ii ON ii.product_id = p.product_id
  JOIN invoice i ON i.invoice_id = ii.invoice_id
  GROUP BY p.stock_code
)
ORDER BY cancellation_rank, stock_code
FETCH FIRST 15 ROWS ONLY;

EXEC DBMS_SESSION.SESSION_TRACE_DISABLE;
