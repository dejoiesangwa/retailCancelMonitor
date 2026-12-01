# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor
"""Load the generated retail CSV into Oracle's all-text staging table.

Python only transports source values. Validation, cleaning, cancellation rules, and
normalized loading remain inside PKG_RETAIL_MONITOR in Oracle PL/SQL.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import os
import sys
from pathlib import Path

from dotenv import load_dotenv

PROJECT_ROOT = Path(__file__).resolve().parents[2]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from python.common.db import connect  # noqa: E402


EXPECTED_HEADERS = [
    "source_row_number",
    "InvoiceNo",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "UnitPrice",
    "CustomerID",
    "Country",
]

INSERT_SQL = """
INSERT INTO stg_retail_transaction (
  batch_id,
  source_row_number,
  invoice_no_text,
  stock_code_text,
  description_text,
  quantity_text,
  invoice_date_text,
  unit_price_text,
  customer_id_text,
  country_text
) VALUES (
  :1, :2, :3, :4, :5, :6, :7, :8, :9, :10
)
"""


def none_if_blank(value: str | None) -> str | None:
    if value is None:
        return None
    value = value.strip()
    return value or None


def file_sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest().upper()


def load_csv(csv_path: Path, batch_size: int, process: bool) -> int:
    if not csv_path.exists():
        raise FileNotFoundError(f"Input CSV does not exist: {csv_path}")

    connection = connect()
    cursor = connection.cursor()
    batch_id_var = cursor.var(int)
    loaded_count = 0

    try:
        cursor.execute(
            """
            INSERT INTO load_batch (
              source_file_name, source_sha256, status
            ) VALUES (
              :file_name, :source_hash, 'STARTED'
            ) RETURNING batch_id INTO :batch_id
            """,
            file_name=csv_path.name,
            source_hash=file_sha256(csv_path),
            batch_id=batch_id_var,
        )
        batch_id = int(batch_id_var.getvalue()[0])

        with csv_path.open("r", newline="", encoding="utf-8-sig") as handle:
            reader = csv.DictReader(handle)
            if reader.fieldnames != EXPECTED_HEADERS:
                raise ValueError(
                    f"Unexpected CSV headers: {reader.fieldnames!r}; "
                    f"expected {EXPECTED_HEADERS!r}"
                )

            pending: list[tuple[object, ...]] = []
            for row in reader:
                pending.append(
                    (
                        batch_id,
                        int(row["source_row_number"]),
                        none_if_blank(row["InvoiceNo"]),
                        none_if_blank(row["StockCode"]),
                        none_if_blank(row["Description"]),
                        none_if_blank(row["Quantity"]),
                        none_if_blank(row["InvoiceDate"]),
                        none_if_blank(row["UnitPrice"]),
                        none_if_blank(row["CustomerID"]),
                        none_if_blank(row["Country"]),
                    )
                )
                if len(pending) >= batch_size:
                    cursor.executemany(INSERT_SQL, pending)
                    loaded_count += len(pending)
                    pending.clear()
                    print(f"Staged {loaded_count:,} rows", flush=True)

            if pending:
                cursor.executemany(INSERT_SQL, pending)
                loaded_count += len(pending)
                print(f"Staged {loaded_count:,} rows", flush=True)

        cursor.execute(
            """
            UPDATE load_batch
            SET source_row_count = :row_count,
                status = 'STAGED'
            WHERE batch_id = :batch_id
            """,
            row_count=loaded_count,
            batch_id=batch_id,
        )
        connection.commit()

        if process:
            print(f"Calling PKG_RETAIL_MONITOR.PROCESS_BATCH({batch_id})", flush=True)
            cursor.callproc("pkg_retail_monitor.process_batch", [batch_id])
            connection.commit()

        print(f"Batch {batch_id} completed Python staging for {loaded_count:,} rows.")
        return batch_id
    except Exception as exc:
        connection.rollback()
        try:
            if "batch_id" in locals():
                cursor.execute(
                    """
                    UPDATE load_batch
                    SET status = 'FAILED',
                        load_completed_at = SYSTIMESTAMP,
                        error_message = :message
                    WHERE batch_id = :batch_id
                    """,
                    message=str(exc)[:1000],
                    batch_id=batch_id,
                )
                connection.commit()
        finally:
            raise
    finally:
        cursor.close()
        connection.close()


def main() -> None:
    load_dotenv()
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--csv",
        type=Path,
        default=Path(os.getenv("RETAIL_SAMPLE_CSV", "data/raw/retail_1000_rows.csv")),
    )
    parser.add_argument(
        "--batch-size",
        type=int,
        default=int(os.getenv("ORACLE_BATCH_SIZE", "1000")),
    )
    parser.add_argument(
        "--process",
        action="store_true",
        help="Call the Oracle PL/SQL package after staging finishes.",
    )
    args = parser.parse_args()
    load_csv(args.csv.resolve(), args.batch_size, args.process)


if __name__ == "__main__":
    main()
