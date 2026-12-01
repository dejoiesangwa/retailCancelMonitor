# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor
"""FastAPI dashboard entrypoint for Vercel.

Streamlit remains the richer local interface. Vercel imports the ASGI ``app`` object in
this module and serves a lightweight, server-rendered view over the same Oracle views.
No cleaning or cancellation rule is duplicated here.
"""

from __future__ import annotations

import html
import sys
from pathlib import Path
from typing import Any

from fastapi import FastAPI, HTTPException
from fastapi.responses import HTMLResponse

PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from python.common.db import connect_dashboard, dashboard_owner  # noqa: E402

ORACLE_OWNER = dashboard_owner()


app = FastAPI(
    title="Retail Cancellation Monitor",
    description="Read-only dashboard backed by Oracle PL/SQL reporting views.",
    version="1.0.0",
)


def fetch_one(sql: str) -> dict[str, Any]:
    with connect_dashboard() as connection:
        with connection.cursor() as cursor:
            cursor.execute(sql)
            columns = [item[0].lower() for item in cursor.description]
            row = cursor.fetchone()
            if row is None:
                return {}
            return dict(zip(columns, row, strict=True))


def fetch_all(sql: str) -> list[dict[str, Any]]:
    with connect_dashboard() as connection:
        with connection.cursor() as cursor:
            cursor.execute(sql)
            columns = [item[0].lower() for item in cursor.description]
            return [dict(zip(columns, row, strict=True)) for row in cursor.fetchall()]


def number(value: object) -> str:
    return f"{int(value or 0):,}"


def money(value: object) -> str:
    return f"£{float(value or 0):,.2f}"


def quality_rows(rows: list[dict[str, Any]]) -> str:
    if not rows:
        return '<tr><td colspan="3">No recorded issues</td></tr>'
    return "".join(
        "<tr>"
        f"<td>{html.escape(str(row['issue_code']))}</td>"
        f"<td>{html.escape(str(row['severity']))}</td>"
        f"<td>{number(row['issue_count'])}</td>"
        "</tr>"
        for row in rows
    )


@app.get("/api/health")
def health() -> dict[str, object]:
    try:
        database = fetch_one(
            """
            SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
                   TO_CHAR(SYSTIMESTAMP, 'YYYY-MM-DD HH24:MI:SS TZH:TZM') AS database_time
            FROM dual
            """
        )
    except Exception as exc:
        raise HTTPException(status_code=503, detail=f"Oracle unavailable: {exc}") from exc
    return {"status": "ok", **database}


@app.get("/api/summary")
def summary() -> dict[str, object]:
    try:
        metrics = fetch_one(
            f"""
            SELECT NVL(SUM(sales_value), 0) AS gross_sales,
                   NVL(SUM(cancellation_value), 0) AS cancellation_value,
                   NVL(SUM(line_amount), 0) AS signed_net_value,
                   COUNT(DISTINCT CASE WHEN transaction_type = 'SALE' THEN invoice_no END)
                     AS sale_invoices,
                   COUNT(DISTINCT CASE WHEN transaction_type = 'CANCELLATION' THEN invoice_no END)
                     AS cancellation_invoices,
                   COUNT(*) AS loaded_lines
            FROM {ORACLE_OWNER}.vw_transaction_detail
            """
        )
        issues = fetch_all(
            f"""
            SELECT issue_code, severity, SUM(issue_count) AS issue_count
            FROM {ORACLE_OWNER}.vw_data_quality_summary
            GROUP BY issue_code, severity
            ORDER BY severity, issue_count DESC, issue_code
            """
        )
    except Exception as exc:
        raise HTTPException(status_code=503, detail=f"Oracle query failed: {exc}") from exc
    return {"metrics": metrics, "quality_issues": issues}


@app.get("/", response_class=HTMLResponse)
def dashboard() -> HTMLResponse:
    try:
        payload = summary()
        metrics = payload["metrics"]
        issues = payload["quality_issues"]
    except HTTPException as exc:
        message = html.escape(str(exc.detail))
        return HTMLResponse(
            f"""
            <!doctype html>
            <html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
            <title>Retail Cancellation Monitor</title>
            <style>body{{font-family:Arial,sans-serif;max-width:860px;margin:4rem auto;padding:0 1.5rem;color:#17233c}}code{{white-space:pre-wrap}}</style>
            </head><body><h1>Retail Cancellation Monitor</h1>
            <p>The Vercel application is running, but it cannot reach Oracle.</p>
            <code>{message}</code>
            <p>Configure <strong>ORACLE_USER</strong>, <strong>ORACLE_PASSWORD</strong>, and <strong>ORACLE_DSN</strong> in Vercel. A local <code>localhost</code> Oracle XE database is not reachable from Vercel.</p>
            </body></html>
            """,
            status_code=503,
        )

    return HTMLResponse(
        f"""
        <!doctype html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width,initial-scale=1">
          <title>Retail Cancellation Monitor</title>
          <style>
            :root{{--ink:#17233c;--teal:#0e7490;--coral:#cf6f55;--paper:#f7f4ee;--line:#dce4e8}}
            *{{box-sizing:border-box}} body{{margin:0;background:var(--paper);color:var(--ink);font-family:Arial,sans-serif}}
            main{{max-width:1120px;margin:0 auto;padding:56px 24px 80px}}
            h1{{font-size:clamp(2.2rem,5vw,4.4rem);line-height:1;margin:0 0 14px}} .lead{{font-size:1.15rem;color:#58657a;margin-bottom:46px}}
            .metrics{{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:1px;background:var(--line);border:1px solid var(--line)}}
            .metric{{background:white;padding:26px 22px}} .metric strong{{display:block;font-size:1.9rem;color:var(--teal);margin-bottom:8px}} .metric span{{color:#58657a}}
            section{{margin-top:48px}} h2{{font-size:1.6rem;border-bottom:3px solid var(--teal);padding-bottom:12px}}
            table{{width:100%;border-collapse:collapse;background:white}} th,td{{padding:14px 16px;text-align:left;border-bottom:1px solid var(--line)}} th{{color:var(--teal)}} td:last-child,th:last-child{{text-align:right}}
            footer{{margin-top:42px;color:#58657a;font-size:.9rem}} a{{color:var(--teal)}}
          </style>
        </head>
        <body><main>
          <h1>Retail Cancellation Monitor</h1>
          <p class="lead">Live Oracle views with PL/SQL-owned validation and cancellation rules</p>
          <div class="metrics">
            <div class="metric"><strong>{money(metrics['gross_sales'])}</strong><span>Gross sales</span></div>
            <div class="metric"><strong>{money(metrics['cancellation_value'])}</strong><span>Cancellation value</span></div>
            <div class="metric"><strong>{money(metrics['signed_net_value'])}</strong><span>Signed net value</span></div>
            <div class="metric"><strong>{number(metrics['sale_invoices'])}</strong><span>Sale invoices</span></div>
            <div class="metric"><strong>{number(metrics['cancellation_invoices'])}</strong><span>Cancellation invoices</span></div>
            <div class="metric"><strong>{number(metrics['loaded_lines'])}</strong><span>Loaded transaction lines</span></div>
          </div>
          <section><h2>Data-quality evidence</h2>
            <table><thead><tr><th>Issue</th><th>Severity</th><th>Count</th></tr></thead>
            <tbody>{quality_rows(issues)}</tbody></table>
          </section>
          <footer>Read-only Vercel interface. Oracle PL/SQL remains the authoritative processing layer. JSON is available at <a href="/api/summary">/api/summary</a>.</footer>
        </main></body></html>
        """
    )
