# Phase IV data dictionary

## Core tables

### COUNTRY

| Column | Type | Null? | Key/rule | Meaning |
|---|---|---|---|---|
| `country_id` | NUMBER identity | No | PK | Surrogate country key |
| `country_name` | VARCHAR2(100) | No | UQ plus case-insensitive unique index | Source country label |

### CUSTOMER

| Column | Type | Null? | Key/rule | Meaning |
|---|---|---|---|---|
| `customer_id` | NUMBER | No | PK, greater than zero | Source customer identifier |
| `created_at` | TIMESTAMP | No | Default `SYSTIMESTAMP` | Database creation time |

### PRODUCT

| Column | Type | Null? | Key/rule | Meaning |
|---|---|---|---|---|
| `product_id` | NUMBER identity | No | PK | Surrogate product key |
| `stock_code` | VARCHAR2(40) | No | UQ | Source stock code |
| `description` | VARCHAR2(500) | No | Required | Selected product description; originals remain in staging |
| `created_at` | TIMESTAMP | No | Default `SYSTIMESTAMP` | Database creation time |

### INVOICE

| Column | Type | Null? | Key/rule | Meaning |
|---|---|---|---|---|
| `invoice_id` | NUMBER identity | No | PK | Surrogate invoice key |
| `invoice_no` | VARCHAR2(40) | No | UQ | Source invoice number |
| `invoice_date` | TIMESTAMP | No | Indexed | Source transaction date/time |
| `customer_id` | NUMBER | Yes | FK to `CUSTOMER`, delete set null | Optional source customer |
| `country_id` | NUMBER | No | FK to `COUNTRY`, no action | Invoice country |
| `transaction_type` | VARCHAR2(12) | No | `SALE` or `CANCELLATION` | Derived from invoice prefix |
| `source_batch_id` | NUMBER | No | FK to `LOAD_BATCH`, no action | Load lineage |
| `created_at` | TIMESTAMP | No | Default `SYSTIMESTAMP` | Database creation time |

### INVOICE_ITEM

| Column | Type | Null? | Key/rule | Meaning |
|---|---|---|---|---|
| `invoice_item_id` | NUMBER identity | No | PK | Line surrogate key |
| `invoice_id` | NUMBER | No | FK to `INVOICE`, delete cascade | Parent invoice |
| `product_id` | NUMBER | No | FK to `PRODUCT`, no action | Referenced product |
| `quantity` | NUMBER(12,2) | No | Nonzero | Positive sale or negative cancellation quantity |
| `unit_price` | NUMBER(12,4) | No | Greater than zero | Source unit price |
| `source_row_number` | NUMBER | No | At least 2; unique per invoice | Workbook lineage |
| `line_amount` | NUMBER(18,4) virtual | Derived | `quantity * unit_price` | Signed line value |

## Support tables

### LOAD_BATCH

| Column | Type | Null? | Rule | Meaning |
|---|---|---|---|---|
| `batch_id` | NUMBER identity | No | PK | Load identifier |
| `source_file_name` | VARCHAR2(255) | No | Required | Loaded CSV name |
| `source_sha256` | CHAR(64) | Yes | SHA-256 text | Loaded-file fingerprint |
| `load_started_at` | TIMESTAMP | No | Default now | Start time |
| `load_completed_at` | TIMESTAMP | Yes | Set by PL/SQL | Completion/failure time |
| `source_row_count` | NUMBER | No | At least zero | Rows staged by Python |
| `status` | VARCHAR2(20) | No | Controlled status list | Batch lifecycle |
| `error_message` | VARCHAR2(1000) | Yes | Set on failure | Retained exception text |

### STG_RETAIL_TRANSACTION

All eight source values use text columns by design. `stage_row_id` is the PK;
`(batch_id, source_row_number)` is unique. `row_status` is `NEW`, `VALID`, `REJECTED`,
`DUPLICATE`, or `LOADED`. `issue_count` reconciles to `DATA_QUALITY_ISSUE`.

### DATA_QUALITY_ISSUE

One named issue per staging row. `severity` is `WARNING` or `ERROR`. Deleting a staging row
cascades to its issues. The current pipeline never silently drops a source problem.

### ETL_CLEANING_LOG

Stores each cleaning step and its affected-row count for a load batch. It provides the
counted evidence required by Phase IV.

### AUDIT_LOG

Stores invoice insert, update, and delete events with record key, old/new text values,
database username, and timestamp. It has no parent foreign key so historical audit evidence
survives a business-row deletion.

## Views

| View | Purpose |
|---|---|
| `VW_TRANSACTION_DETAIL` | Reporting join with signed, sales, and cancellation values |
| `VW_DAILY_SALES_SUMMARY` | Daily country totals and distinct invoice counts |
| `VW_CUSTOMER_INVOICE_MASKED` | Protected view with masked customer IDs and no internal keys |
| `VW_DATA_QUALITY_SUMMARY` | Issue counts by batch, code, and severity |
