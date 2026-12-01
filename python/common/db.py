# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor
"""Create Oracle connections from environment variables without storing secrets."""

from __future__ import annotations

import os
import re

import oracledb
from dotenv import load_dotenv


def oracle_settings(prefix: str = "ORACLE") -> dict[str, str]:
    load_dotenv()
    settings = {
        "user": os.getenv(f"{prefix}_USER", "").strip(),
        "password": os.getenv(f"{prefix}_PASSWORD", ""),
        "dsn": os.getenv(f"{prefix}_DSN", "").strip(),
    }
    missing = [name for name, value in settings.items() if not value]
    if missing:
        env_names = ", ".join(f"{prefix}_{name.upper()}" for name in missing)
        raise RuntimeError(f"Missing required environment settings: {env_names}")
    return settings


def _connect_with_prefix(prefix: str) -> oracledb.Connection:
    settings = oracle_settings(prefix)
    wallet_location = os.getenv("ORACLE_WALLET_LOCATION", "").strip()
    wallet_password = os.getenv("ORACLE_WALLET_PASSWORD", "")
    config_dir = os.getenv("ORACLE_CONFIG_DIR", "").strip()
    if wallet_location:
        settings["wallet_location"] = wallet_location
    if wallet_password:
        settings["wallet_password"] = wallet_password
    if config_dir:
        settings["config_dir"] = config_dir
    return oracledb.connect(**settings)


def connect() -> oracledb.Connection:
    """Return the administrator connection used by loaders and test scripts."""
    return _connect_with_prefix("ORACLE")


def connect_dashboard() -> oracledb.Connection:
    """Return the least-privilege dashboard connection."""
    return _connect_with_prefix("DASHBOARD_ORACLE")


def dashboard_owner() -> str:
    """Return a validated schema identifier for qualified read-only views."""
    load_dotenv()
    owner = os.getenv("DASHBOARD_ORACLE_OWNER", "dejoie_admin").strip().upper()
    if not re.fullmatch(r"[A-Z][A-Z0-9_$#]{0,29}", owner):
        raise RuntimeError("DASHBOARD_ORACLE_OWNER is not a valid Oracle identifier")
    return owner
