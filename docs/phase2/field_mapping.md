# Source-to-target field mapping

| Source field | Staging column | Normalized target | Rule |
|---|---|---|---|
| Excel row number | `source_row_number` | `invoice_item.source_row_number` | Preserve original row lineage; header is row 1 |
| `InvoiceNo` | `invoice_no_text` | `invoice.invoice_no` | Trim; `C` prefix sets `CANCELLATION`, otherwise `SALE` |
| `StockCode` | `stock_code_text` | `product.stock_code` | Required; trim; unique product business key |
| `Description` | `description_text` | `product.description` | Required for valid row; deterministic maximum text for first product insert |
| `Quantity` | `quantity_text` | `invoice_item.quantity` | Convert only in PL/SQL; sale must be positive and cancellation negative |
| `InvoiceDate` | `invoice_date_text` | `invoice.invoice_date` | Convert with `YYYY-MM-DD HH24:MI:SS` |
| `UnitPrice` | `unit_price_text` | `invoice_item.unit_price` | Convert in PL/SQL; must be greater than zero |
| `CustomerID` | `customer_id_text` | `customer.customer_id`, `invoice.customer_id` | Positive whole number when present; blank remains null and records a warning |
| `Country` | `country_text` | `country.country_name`, `invoice.country_id` | Required; trim; referenced parent uses no-action deletion |
