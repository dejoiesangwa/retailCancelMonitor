"""Create Oracle connections from environment variables without storing secrets."""

from __future__ import annotations

import os

import oracledb
from dotenv import load_dotenv


def oracle_settings() -> dict[str, str]:
    load_dotenv()
    settings = {
        "user": os.getenv("ORACLE_USER", "").strip(),
        "password": os.getenv("ORACLE_PASSWORD", ""),
        "dsn": os.getenv("ORACLE_DSN", "").strip(),
    }
    missing = [name for name, value in settings.items() if not value]
    if missing:
        env_names = ", ".join(f"ORACLE_{name.upper()}" for name in missing)
        raise RuntimeError(f"Missing required environment settings: {env_names}")
    return settings


def connect() -> oracledb.Connection:
    """Return a thin-mode Oracle connection to the project PDB."""
    return oracledb.connect(**oracle_settings())
