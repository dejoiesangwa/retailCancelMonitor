# Retail Cancellation Monitor ERD

GitHub renders this Mermaid diagram. Edit `erd.mmd` to change the source.

```mermaid
erDiagram
  LOAD_BATCH ||--o{ STG_RETAIL_TRANSACTION : contains
  STG_RETAIL_TRANSACTION ||--o{ DATA_QUALITY_ISSUE : has
  LOAD_BATCH ||--o{ ETL_CLEANING_LOG : records
  LOAD_BATCH ||--o{ INVOICE : sourced
  COUNTRY ||--o{ INVOICE : classifies
  CUSTOMER o|--o{ INVOICE : places
  INVOICE ||--|{ INVOICE_ITEM : contains
  PRODUCT ||--o{ INVOICE_ITEM : identifies

  COUNTRY {
    number country_id PK
    varchar country_name UK
  }
  CUSTOMER {
    number customer_id PK
  }
  PRODUCT {
    number product_id PK
    varchar stock_code UK
    varchar description
  }
  INVOICE {
    number invoice_id PK
    varchar invoice_no UK
    timestamp invoice_date
    number customer_id FK
    number country_id FK
    varchar transaction_type
    number source_batch_id FK
  }
  INVOICE_ITEM {
    number invoice_item_id PK
    number invoice_id FK
    number product_id FK
    number quantity
    number unit_price
    number line_amount
  }
```
