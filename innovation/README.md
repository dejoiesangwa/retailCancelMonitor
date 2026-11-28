# Sales and Cancellation Integrity Dashboard

The innovation is intentionally small and explainable: a Python Streamlit dashboard
that reads Oracle views. It does not duplicate validation or cancellation rules in the
interface.

## Why it is useful

Ordinary sales reports can overstate performance when cancellation lines are mixed
with sales. This dashboard places gross sales, cancellation value, signed net value,
and unresolved data-quality exceptions together so the user can see whether a number
is both commercially meaningful and supported by clean data.

## Run

1. Complete the Oracle schema and load a batch.
2. Copy `.env.example` to `.env` and enter the local PDB connection values.
3. Install dependencies: `python -m pip install -r requirements.txt`.
4. Run: `streamlit run innovation/app.py`.

The dashboard provides overview KPIs, daily trends, cancellation products, transaction
details, and quality issue counts. Filters are sent as bind variables to Oracle.

For Vercel, use the lightweight FastAPI adapter in `api/index.py`; Vercel does not import
the Streamlit script as an ASGI application. See `docs/deployment/vercel.md`.
