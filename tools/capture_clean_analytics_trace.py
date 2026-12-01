# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor | local evidence helper
"""Warm and trace the Phase VI analytics query without exposing credentials."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from python.common.db import connect  # noqa: E402

QUERY = """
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
FETCH FIRST 15 ROWS ONLY
"""


def main() -> None:
    with connect() as connection:
        with connection.cursor() as cursor:
            cursor.execute(QUERY)
            cursor.fetchall()
            cursor.execute("ALTER SESSION SET tracefile_identifier = 'RCM_ANALYTICS_CLEAN'")
            cursor.callproc(
                "DBMS_SESSION.SESSION_TRACE_ENABLE",
                keyword_parameters={"waits": True, "binds": True},
            )
            cursor.execute(QUERY + "\n/* phase6 traced analytics */")
            rows = cursor.fetchall()
            cursor.callproc("DBMS_SESSION.SESSION_TRACE_DISABLE")
            cursor.execute("SELECT value FROM v$diag_info WHERE name = 'Default Trace File'")
            trace_file = cursor.fetchone()[0]
    print(f"ROWS={len(rows)}")
    print(f"TRACE_FILE={trace_file}")


if __name__ == "__main__":
    main()
