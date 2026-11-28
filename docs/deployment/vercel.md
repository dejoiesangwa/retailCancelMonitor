# Vercel deployment

Vercel cannot import a Streamlit script as its Python application object. The repository
therefore keeps `innovation/app.py` for local Streamlit use and provides `api/index.py` as
a lightweight FastAPI/ASGI interface for Vercel. Both interfaces query the same Oracle
views; neither performs cleaning or cancellation classification.

## Entry point

`pyproject.toml` declares:

```toml
[tool.vercel]
entrypoint = "api.index:app"
```

## Required Vercel environment variables

- `ORACLE_USER`
- `ORACLE_PASSWORD`
- `ORACLE_DSN`

For Oracle Autonomous Database or another wallet-based connection, also configure:

- `ORACLE_CONFIG_DIR`
- `ORACLE_WALLET_LOCATION`
- `ORACLE_WALLET_PASSWORD`

Never upload a wallet or password to GitHub. Store them as encrypted Vercel environment
variables or use an approved external secret/file mechanism.

## Network requirement

`localhost:1521/...` works only on the computer running Oracle XE. Vercel cannot connect
to that local address. The deployment needs an Oracle database endpoint reachable from
Vercel, such as a properly configured Oracle Autonomous Database. The schema, views, and
PL/SQL package must be installed in that remote database first.

## Routes

- `/` — server-rendered dashboard
- `/api/summary` — JSON metrics and quality counts
- `/api/health` — Oracle connectivity check

If Oracle settings or network access are missing, `/` displays a configuration message
and the API routes return HTTP 503 rather than exposing a stack trace.

## Deploy

1. Push the latest `main` branch.
2. Redeploy the existing Vercel project, or import the repository again.
3. Set the environment variables for Production and Preview as required.
4. Open `/api/health` and confirm it returns `{"status":"ok", ...}`.

Vercel's official Python guidance requires an importable application at a recognized
entrypoint or a custom `tool.vercel.entrypoint` setting. See:
<https://vercel.com/kb/guide/ship-a-fastapi-app-on-vercel>.
