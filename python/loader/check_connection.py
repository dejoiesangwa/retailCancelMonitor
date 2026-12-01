# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor
"""Verify that the configured Oracle account is connected to the intended PDB."""

from __future__ import annotations

import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from python.common.db import connect  # noqa: E402


def main() -> None:
    with connect() as connection:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT SYS_CONTEXT('USERENV', 'SESSION_USER'),
                       SYS_CONTEXT('USERENV', 'CON_NAME'),
                       TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS TZH:TZM')
                FROM dual
                """
            )
            username, pdb_name, captured_at = cursor.fetchone()
            print(f"Connected user: {username}")
            print(f"PDB: {pdb_name}")
            print(f"Database time: {captured_at}")


if __name__ == "__main__":
    main()
