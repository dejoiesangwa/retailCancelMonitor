# Phase II normalization from UNF to 3NF

## Source structure and functional dependencies

The workbook stores one row per invoice line. Invoice data repeats for every product line.
The main dependencies used in the design are:

- `InvoiceNo -> InvoiceDate, CustomerID, Country, TransactionType`
- `StockCode -> Description` as the project product-master rule
- `(InvoiceNo, SourceRowNumber) -> StockCode, Quantity, UnitPrice`
- `CountryName -> CountryID` after surrogate-key creation

The source contains 647 stock codes with more than one historical description, so PL/SQL
stores one deterministic description for a new product and preserves every original text in
staging. It does not pretend the source is perfectly consistent.

## UNF example

One conceptual invoice record contains a repeating product group:

`Invoice 543029, 2011-02-02 15:13, customer 13576, United Kingdom, items {`
`(21137, BLACK RECORD COVER FRAME, 72, 3.39),`
`(82001S, VINYL RECORD FRAME SILVER, 24, 3.39),`
`(82578, KITCHEN METAL SIGN, 12, 0.55), ... }`

The item set is a repeating group and cannot be addressed as one atomic relational value.

## First normal form

Make every field atomic and store one row per invoice line. The source workbook already
resembles 1NF, but it repeats invoice, customer, country, and product-description facts.

| InvoiceNo | InvoiceDate | CustomerID | Country | StockCode | Description | Quantity | UnitPrice |
|---|---|---:|---|---|---|---:|---:|
| 543029 | 2011-02-02 15:13 | 13576 | United Kingdom | 21137 | BLACK RECORD COVER FRAME | 72 | 3.39 |
| 543029 | 2011-02-02 15:13 | 13576 | United Kingdom | 82001S | VINYL RECORD FRAME SILVER | 24 | 3.39 |
| 543029 | 2011-02-02 15:13 | 13576 | United Kingdom | 82578 | KITCHEN METAL SIGN | 12 | 0.55 |

## Second normal form

With line identity `(InvoiceNo, SourceRowNumber)`, invoice date, customer, and country
depend only on `InvoiceNo`, while description depends on `StockCode`. Move those partial
dependencies to `INVOICE` and `PRODUCT`. Keep quantity and unit price in `INVOICE_ITEM`.

## Third normal form

Move the country name to `COUNTRY` and reference it from `INVOICE`. Keep customer identity
in `CUSTOMER`. No non-key business attribute in a core table depends on another non-key
attribute.

- `COUNTRY(CountryID, CountryName)`
- `CUSTOMER(CustomerID, CreatedAt)`
- `PRODUCT(ProductID, StockCode, Description, CreatedAt)`
- `INVOICE(InvoiceID, InvoiceNo, InvoiceDate, CustomerID, CountryID, TransactionType, SourceBatchID)`
- `INVOICE_ITEM(InvoiceItemID, InvoiceID, ProductID, Quantity, UnitPrice, SourceRowNumber)`

The support tables do not change the core normalization. They provide staging lineage,
quality evidence, cleaning counts, and audit history.
