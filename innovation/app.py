# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor
"""Streamlit interface for the Oracle Retail Cancellation Monitor."""

from __future__ import annotations

import sys
from datetime import date, timedelta
from pathlib import Path

import pandas as pd
import plotly.express as px
import streamlit as st

PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from python.common.db import connect_dashboard, dashboard_owner  # noqa: E402

ORACLE_OWNER = dashboard_owner()


st.set_page_config(
    page_title="Retail Cancellation Monitor",
    page_icon="🧾",
    layout="wide",
)


@st.cache_data(ttl=60)
def query_dataframe(sql: str, binds: dict[str, object] | None = None) -> pd.DataFrame:
    with connect_dashboard() as connection:
        with connection.cursor() as cursor:
            cursor.execute(sql, binds or {})
            columns = [item[0].lower() for item in cursor.description]
            return pd.DataFrame(cursor.fetchall(), columns=columns)


def money(value: object) -> str:
    if value is None or pd.isna(value):
        value = 0
    return f"£{float(value):,.2f}"


st.title("Retail Cancellation Monitor")
st.caption("Oracle PL/SQL rules • Python dashboard • UCI Online Retail data")

try:
    bounds = query_dataframe(
        f"SELECT min_date, max_date FROM {ORACLE_OWNER}.vw_dashboard_bounds"
    )
    countries = query_dataframe(
        f"SELECT country_name FROM {ORACLE_OWNER}.vw_dashboard_countries "
        "ORDER BY country_name"
    )["country_name"].tolist()
    connection_identity = query_dataframe(
        "SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name, "
        "SYS_CONTEXT('USERENV', 'SESSION_USER') AS session_user FROM dual"
    ).iloc[0]
except Exception as exc:
    st.error("The dashboard could not connect to the prepared Oracle schema.")
    st.code(str(exc))
    st.info("Check `.env`, run the schema scripts, then load and process a batch.")
    st.stop()

if bounds.empty or bounds.iloc[0]["min_date"] is None:
    st.warning("The schema is available, but no processed invoices have been loaded yet.")
    st.stop()

minimum_date = pd.to_datetime(bounds.iloc[0]["min_date"]).date()
maximum_date = pd.to_datetime(bounds.iloc[0]["max_date"]).date()

with st.sidebar:
    st.header("Filters")
    selected_dates = st.date_input(
        "Transaction dates",
        value=(minimum_date, maximum_date),
        min_value=minimum_date,
        max_value=maximum_date,
    )
    selected_country = st.selectbox("Country", ["All countries", *countries])
    invoice_search = st.text_input(
        "Exact invoice lookup",
        help="The value is sent to Oracle as a bind variable. Try: ' OR 1=1 --",
    )
    st.caption(
        f"PDB: {connection_identity['pdb_name']} | "
        f"User: {connection_identity['session_user']}"
    )
    if st.button("Refresh Oracle data"):
        st.cache_data.clear()
        st.rerun()

if isinstance(selected_dates, tuple) and len(selected_dates) == 2:
    date_from, date_to = selected_dates
else:
    date_from = date_to = selected_dates if isinstance(selected_dates, date) else minimum_date

binds = {
    "date_from": date_from,
    "date_to_exclusive": date_to + timedelta(days=1),
    "country_name": None if selected_country == "All countries" else selected_country,
    "invoice_search": invoice_search.strip() or None,
}
filter_sql = """
  invoice_date >= :date_from
  AND invoice_date < :date_to_exclusive
  AND (:country_name IS NULL OR country_name = :country_name)
  AND (:invoice_search IS NULL OR invoice_no = :invoice_search)
"""

overview = query_dataframe(
    f"""
    SELECT NVL(SUM(sales_value), 0) AS gross_sales,
           NVL(SUM(cancellation_value), 0) AS cancellation_value,
           NVL(SUM(line_amount), 0) AS signed_net_value,
           COUNT(DISTINCT CASE WHEN transaction_type = 'SALE' THEN invoice_no END)
             AS sale_invoices,
           COUNT(DISTINCT CASE WHEN transaction_type = 'CANCELLATION' THEN invoice_no END)
             AS cancellation_invoices
    FROM {ORACLE_OWNER}.vw_transaction_detail
    WHERE {filter_sql}
    """,
    binds,
).iloc[0]

metric_columns = st.columns(5)
metric_columns[0].metric("Gross sales", money(overview["gross_sales"]))
metric_columns[1].metric("Cancellation value", money(overview["cancellation_value"]))
metric_columns[2].metric("Signed net", money(overview["signed_net_value"]))
metric_columns[3].metric("Sale invoices", f"{int(overview['sale_invoices']):,}")
metric_columns[4].metric(
    "Cancellation invoices", f"{int(overview['cancellation_invoices']):,}"
)

overview_tab, cancellation_tab, quality_tab, detail_tab, security_tab = st.tabs(
    ["Overview", "Cancellations", "Data quality", "Transactions", "Security"]
)

with overview_tab:
    trend = query_dataframe(
        f"""
        SELECT TRUNC(invoice_date) AS transaction_day,
               SUM(sales_value) AS gross_sales,
               SUM(cancellation_value) AS cancellation_value,
               SUM(line_amount) AS signed_net_value
        FROM {ORACLE_OWNER}.vw_transaction_detail
        WHERE {filter_sql}
        GROUP BY TRUNC(invoice_date)
        ORDER BY transaction_day
        """,
        binds,
    )
    if not trend.empty:
        trend["transaction_day"] = pd.to_datetime(trend["transaction_day"])
        chart_data = trend.melt(
            id_vars="transaction_day",
            value_vars=["gross_sales", "cancellation_value", "signed_net_value"],
            var_name="measure",
            value_name="value",
        )
        st.plotly_chart(
            px.line(
                chart_data,
                x="transaction_day",
                y="value",
                color="measure",
                labels={"value": "Value (£)", "transaction_day": "Date"},
            ),
            use_container_width=True,
        )

with cancellation_tab:
    cancelled_products = query_dataframe(
        f"""
        SELECT stock_code,
               description,
               SUM(ABS(quantity)) AS cancelled_units,
               SUM(cancellation_value) AS cancellation_value
        FROM {ORACLE_OWNER}.vw_transaction_detail
        WHERE {filter_sql}
          AND transaction_type = 'CANCELLATION'
        GROUP BY stock_code, description
        ORDER BY cancellation_value DESC
        FETCH FIRST 15 ROWS ONLY
        """,
        binds,
    )
    st.subheader("Products with the highest cancellation value")
    st.dataframe(cancelled_products, use_container_width=True, hide_index=True)

with quality_tab:
    quality = query_dataframe(
        f"""
        SELECT batch_id, source_file_name, batch_status,
               issue_code, severity, issue_count
        FROM {ORACLE_OWNER}.vw_data_quality_summary
        ORDER BY batch_id DESC, severity, issue_count DESC
        """
    )
    st.subheader("Counted staging issues")
    st.dataframe(quality, use_container_width=True, hide_index=True)
    st.caption(
        "Warnings may be loadable (for example, missing customer ID). "
        "Errors and exact duplicates are excluded from normalized tables."
    )

with detail_tab:
    detail = query_dataframe(
        f"""
        SELECT invoice_no, invoice_date, transaction_type, country_name,
               stock_code, description, quantity, unit_price, line_amount
        FROM {ORACLE_OWNER}.vw_transaction_detail
        WHERE {filter_sql}
        ORDER BY invoice_date DESC, invoice_no, stock_code
        FETCH FIRST 500 ROWS ONLY
        """,
        binds,
    )
    st.dataframe(detail, use_container_width=True, hide_index=True)
    st.caption("The table is capped at 500 rows for a fast classroom demonstration.")

with security_tab:
    security = query_dataframe(
        f"""
        SELECT event_day, table_name, operation_type, action_result, attempt_count
        FROM {ORACLE_OWNER}.vw_audit_security_summary
        ORDER BY event_day DESC, table_name, operation_type, action_result
        """
    )
    st.subheader("Allowed and denied database attempts")
    st.dataframe(security, use_container_width=True, hide_index=True)
    st.caption(
        "The dashboard account has SELECT access to reporting views only. "
        "PL/SQL triggers and the autonomous audit logger enforce and record DML rules."
    )
