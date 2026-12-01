# Phase I business process

## Process name

Retail sales and cancellation integrity monitoring

## Actors and responsibilities

| Actor | Responsibility | CRUD involvement |
|---|---|---|
| Data operator | Selects the preserved source or working sample and starts a load | Creates a load batch and staging rows; reads batch status |
| Python loader | Transports source values without applying business rules | Creates staging rows and updates batch counts/status |
| Oracle PL/SQL engine | Validates, records issues, classifies transactions, and loads normalized data | Creates/updates issues, logs, countries, customers, products, invoices, and lines |
| Retail analyst | Filters reports and investigates cancellations or quality problems | Reads views; does not edit normalized transaction history |
| Database administrator | Creates the PDB, account, tablespaces, and evidence | Creates/configures database objects and reads metadata |

## Main flow

1. The data operator chooses the unchanged source-derived CSV and starts the Python loader.
2. Python creates `LOAD_BATCH`, inserts each source value as text into
   `STG_RETAIL_TRANSACTION`, and marks the batch `STAGED`.
3. `PKG_RETAIL_MONITOR.PROCESS_BATCH` resets prior validation for a safe rerun, checks
   formats and business direction, records each issue, and marks rows valid, rejected, or
   duplicate.
4. PL/SQL loads valid parent records before invoices and invoice lines. It preserves null
   customer IDs and uses the invoice prefix to assign `SALE` or `CANCELLATION`.
5. The analyst reads reporting and protected views through SQL or the Streamlit dashboard.
6. If a rule fails or conversion raises an exception, the package rolls back that
   processing attempt, marks the batch failed, and retains the staged evidence.

## Alternative flows

- Exact duplicate after the first occurrence: record a warning and exclude the later copy.
- Missing customer ID: record a warning and load the invoice with a null customer reference.
- Missing description, non-positive price, invalid date/number, or quantity-direction
  mismatch: record an error and exclude the row from normalized tables.
- Inconsistent country or customer within one invoice: reject all affected rows.

## Published editable sources

- Mermaid: <https://github.com/dejoiesangwa/retailCancelMonitor/blob/main/docs/diagrams/business_process.mmd>
- diagrams.net: <https://github.com/dejoiesangwa/retailCancelMonitor/blob/main/docs/business_process/business_process.drawio>

Both files are text-based, committed, downloadable, and editable. The exported PNG is
stored beside the diagrams.net source for presentation and marking.
