# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor
"""Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I.

Project: Retail Cancellation Monitor | Phase VI access-control and injection tests.
"""

from __future__ import annotations

import sys
from pathlib import Path

import oracledb

PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from python.common.db import connect_dashboard, dashboard_owner  # noqa: E402


def main() -> None:
    owner = dashboard_owner()
    with connect_dashboard() as connection:
        with connection.cursor() as cursor:
            cursor.execute(f"SELECT COUNT(*) FROM {owner}.vw_transaction_detail")
            print(f"PASS | reporting view readable | rows={cursor.fetchone()[0]}")

            payload = "' OR 1=1 --"
            cursor.execute(
                f"SELECT COUNT(*) FROM {owner}.vw_transaction_detail "
                "WHERE invoice_no = :invoice_no",
                invoice_no=payload,
            )
            count = cursor.fetchone()[0]
            if count != 0:
                raise AssertionError("Bind-variable injection test returned rows")
            print("PASS | SQL injection payload treated as data | rows=0")

            try:
                cursor.execute(
                    "INSERT INTO product (stock_code, description) VALUES (:1, :2)",
                    ["DASHBOARD_DENIED", "SHOULD NOT INSERT"],
                )
            except oracledb.DatabaseError as exc:
                print(f"PASS | dashboard DML blocked | {exc}")
                connection.rollback()
            else:
                connection.rollback()
                raise AssertionError("Dashboard account unexpectedly inserted into PRODUCT")


if __name__ == "__main__":
    main()
