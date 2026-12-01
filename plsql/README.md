# Phase V PL/SQL design answers

## 1. Business problems and database ownership

`PRC_PROCESS_RETAIL_BATCH` validates and loads one staging batch as a transaction.
`PRC_PRINT_BATCH_SUMMARY` reports its counted outcomes through an explicit cursor.
`PRC_UPDATE_PRODUCT_DESCRIPTION` applies a controlled description correction and returns
both the cleaned value and affected-row count. The functions calculate cancellation rate,
invoice total, customer net value, and calendar restrictions. This logic belongs in Oracle
so SQL scripts, Python, and future clients receive the same result and cannot replace the
rules with application-specific versions.

## 2. Resilience to column changes

Parameters, variables, cursor columns, and collections use `%TYPE` and `%ROWTYPE` where
they correspond to table columns. Changing a column size therefore updates dependent PL/SQL
types during recompilation rather than leaving hard-coded lengths.

## 3. Values that may change

Batch IDs, dates, invoice numbers, customer IDs, descriptions, and cursor fetch size are
parameters or named variables. Business dates come from `HOLIDAYS` and the security package.
No source identifier or calendar date is embedded in the reusable business subprograms.

## 4. Error handling

Each public procedure and function validates its required inputs and converts Oracle errors
into project error numbers in the `-20000` range. Missing batches, invoices, customers, or
products produce clear messages. Unexpected errors are re-raised so tests and calling tools
cannot mistake a failure for success.

## 5. Transaction ownership

`PKG_RETAIL_MONITOR.PROCESS_BATCH` owns the multi-step load transaction because validation
and normalized loading must succeed or fail together. It uses a savepoint, rollback, commit,
and a failure status. The description-update procedure does not commit; its caller decides
whether the surrounding business transaction should commit or roll back.

## 6. Window-function decisions

The analytics scripts rank cancellation products, compare each transaction day with the
previous day, calculate a running net value, and measure each country's share of sales.
These results guide product investigation, daily monitoring, cumulative reporting, and
country-level review.

## 7. Compilation proof

`database/install.sql` ends with an invalid-object query. The Phase V tests also query
`USER_ERRORS` and fail the documented review if any package, procedure, function, or trigger
is invalid.

## 8. Naming convention

Packages use `PKG_`, procedures use `PRC_`, functions use `FN_`, triggers use `TRG_`, local
variables use `L_`, globals use `G_`, cursors use `C_`, cursor parameters use `CP_`, and
ordinary parameters use `P_`. Consistent prefixes make scope and purpose visible during the
live defence.

## Run order

The numbered files are installed by `database/install.sql`: packages first, then standalone
functions and procedures, analytics for demonstration, and triggers after all dependencies
exist.
