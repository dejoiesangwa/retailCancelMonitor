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
    settings = oracle_settings()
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
