# Sales and Cancellation Integrity Dashboard

The Phase VII innovation is a deliberately small Streamlit dashboard that reads live
Oracle results. It adds practical value by showing commercial measures together with
the quality and security evidence behind them. It does not duplicate validation,
cancellation classification, calendar restrictions, or audit rules in Python.

## Architecture

```text
UCI 1,000-row CSV
        |
Python loader (text transport + executemany)
        |
Oracle staging -> PKG_RETAIL_MONITOR -> normalized tables
        |
Protected reporting views
        |
RCM_DASHBOARD read-only account
        |
Streamlit dashboard
```

Oracle PL/SQL is the source of truth. Python performs source transport and presentation.

## Features

- gross sales, cancellation value, signed net value, and invoice-count KPIs;
- daily trend chart;
- products with the highest cancellation value;
- counted staging issues and batch status;
- filtered transaction detail;
- allowed/denied audit summary;
- exact invoice lookup with an Oracle bind variable;
- visible PDB and session user for live evidence.

## Security

The app uses `DASHBOARD_ORACLE_USER`, not the schema owner. `RCM_DASHBOARD` has only
`CREATE SESSION` and `SELECT` on seven `DEJOIE_ADMIN` views. It cannot update the base
tables or execute the administrative PL/SQL package. Owner names are validated before
they are interpolated; all user values are binds.

## Local versions

- Oracle Database XE 21c
- Python 3.12
- `python-oracledb` 2.5–3.x
- Streamlit 1.40–1.x
- pandas 2.2–3.x
- Plotly 5.24–6.x

## Run locally

1. Complete the database installation and load the 1,000-row CSV.
2. Run `database/setup/06_dashboard_user.sql` as SYSDBA.
3. Copy `.env.example` to the ignored `.env` and enter the local Oracle values.
4. Install and test:

   ```powershell
   py -3.12 -m venv .venv
   .venv\Scripts\python.exe -m pip install -r requirements.txt
   .venv\Scripts\python.exe tests\03_dashboard_security.py
   ```

5. Start the dashboard:

   ```powershell
   .venv\Scripts\streamlit.exe run innovation\app.py
   ```

6. Open <http://localhost:8501>.

The test must report that the seven views are readable, the injection payload returns
zero rows, and direct DML is blocked.

## Screenshots and demonstration

Final images are under `screenshots/innovation/`. During the examination, show the
PDB/user caption, KPI cards, one cancellation result, one data-quality result, and the
Security tab. Then enter `' OR 1=1 --` in the exact invoice field to demonstrate that
the payload is treated as a value.

## Hosting note

`api/index.py` is a small FastAPI/Vercel adapter and `pyproject.toml` defines its entry
point. Vercel cannot connect to Oracle XE running at `localhost`; hosted use requires a
network-accessible Oracle database. Local Streamlit is therefore the assessed live path.
