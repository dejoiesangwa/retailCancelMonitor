-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase V window-function analyses
SET ECHO ON
SET FEEDBACK ON
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

SPOOL tests/results/window_analytics_results.txt

PROMPT 1. Which products create the highest cancellation value?
SELECT stock_code,
       description,
       cancellation_value,
       DENSE_RANK() OVER (ORDER BY cancellation_value DESC) AS cancellation_rank
FROM (
  SELECT stock_code,
         MAX(description) AS description,
         ROUND(SUM(cancellation_value), 2) AS cancellation_value
  FROM vw_transaction_detail
  GROUP BY stock_code
)
ORDER BY cancellation_rank, stock_code
FETCH FIRST 15 ROWS ONLY;

PROMPT 2. How did daily net value change from the preceding transaction day?
SELECT transaction_day,
       signed_net_value,
       LAG(signed_net_value) OVER (ORDER BY transaction_day) AS previous_day_value,
       signed_net_value - LAG(signed_net_value) OVER (ORDER BY transaction_day)
         AS change_from_previous_day
FROM (
  SELECT transaction_day, ROUND(SUM(signed_net_value), 2) AS signed_net_value
  FROM vw_daily_sales_summary
  GROUP BY transaction_day
)
ORDER BY transaction_day;

PROMPT 3. What cumulative net value had the project reached after each day?
SELECT transaction_day,
       daily_net_value,
       SUM(daily_net_value) OVER (
         ORDER BY transaction_day
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_net_value
FROM (
  SELECT TRUNC(invoice_date) AS transaction_day,
         ROUND(SUM(line_amount), 2) AS daily_net_value
  FROM vw_transaction_detail
  GROUP BY TRUNC(invoice_date)
)
ORDER BY transaction_day;

PROMPT 4. What share of gross sales value came from each country?
SELECT country_name,
       gross_sales_value,
       ROUND(
         100 * RATIO_TO_REPORT(gross_sales_value) OVER (),
         2
       ) AS gross_sales_share_pct
FROM (
  SELECT country_name, ROUND(SUM(sales_value), 2) AS gross_sales_value
  FROM vw_transaction_detail
  GROUP BY country_name
)
ORDER BY gross_sales_value DESC;

SPOOL OFF
