# Dataset card

## Identity and provenance

- Dataset: UCI Machine Learning Repository, **Online Retail**
- UCI DOI: <https://doi.org/10.24432/C5BW33>
- License: Creative Commons Attribution 4.0 International (CC BY 4.0)
- Local source workbook: `data/raw/Online Retail.xlsx` (gitignored; never loaded into Oracle)
- Source SHA-256: `43465A06F2CCF7C8B5BD2892BC7DEFB52F97487934FE93B16AE4C3936424676D`
- Project dataset: `data/raw/retail_1000_rows.csv`
- Project dataset SHA-256: `A780C2602DDD3849695C265D985A57026C636332A2676E9AFC8C257E3AD827B6`
- Preservation rule: the selected 1,000-row project CSV is committed unchanged.

## Project dataset structure

- Rows loaded to Oracle staging: **1,000**
- Complete invoices: **21** (16 sale and 5 cancellation invoices)
- Products represented: **814**
- Identified customers: **18**
- Countries represented: **2**
- Sale rows: **990**
- Cancellation rows: **10**
- Date range: **2010-12-03 15:39:00** to **2011-12-08 11:51:00**

Measured conditions in these 1,000 project rows:

| Measure | Count |
|---|---:|
| Missing description | 1 |
| Missing customer ID | 253 |
| Non-positive quantity | 11 |
| Negative quantity without `C` prefix | 1 |
| Non-positive unit price | 1 |
| Later exact duplicate | 5 |
| Products with multiple descriptions | 4 |

Oracle PL/SQL loaded 994 rows, marked 5 later exact duplicates, and rejected 1 row.
The rejected row violated three rules at once: missing description, non-positive price,
and quantity direction.

## Full source structure

- Rows excluding the header: **541,909**
- Columns: **8**
- Date range: **2010-12-01 08:26:00** to **2011-12-09 12:50:00**
- Distinct invoices: **25,900**
- Distinct products: **4,070**
- Distinct customers with an ID: **4,372**
- Distinct countries: **38**
- Sale rows: **532,621**
- Cancellation rows (`InvoiceNo` begins with `C`): **9,288**

## Measured quality conditions

These are source-workbook counts, not project-load counts. The machine-readable source
profile is in `data/source_profile.json`. The project CSV profile is in
`data/project_dataset_profile.json`.

| Measure | Count |
|---|---:|
| `missing_invoice_no` | 0 |
| `missing_stock_code` | 0 |
| `missing_description` | 1,454 |
| `missing_customer_id` | 135,080 |
| `missing_country` | 0 |
| `invalid_quantity` | 0 |
| `nonpositive_quantity` | 10,624 |
| `negative_quantity_without_c_prefix` | 1,336 |
| `c_prefix_with_positive_quantity` | 0 |
| `invalid_unit_price` | 0 |
| `nonpositive_unit_price` | 2,517 |
| `invalid_invoice_date` | 0 |
| `exact_duplicate_rows_beyond_first` | 5,268 |
| `invoices_with_multiple_customers` | 0 |
| `invoices_with_multiple_countries` | 0 |
| `products_with_multiple_descriptions` | 647 |
| `customers_with_multiple_countries` | 8 |

## Project interpretation

- A `C` prefix is the source dataset's documented cancellation indicator.
- Missing `CustomerID` values remain null; the project does not invent an “unknown customer.”
- Raw rows first enter an all-text staging table. PL/SQL then validates conversions,
  records issues, marks exact duplicates after the first occurrence, and loads valid
  data into normalized tables.
- Negative quantities without a `C` prefix and non-positive prices are retained in
  staging and reported as data-quality issues rather than silently corrected.

## Project dataset

`data/raw/retail_1000_rows.csv` is the project dataset. It contains exactly
**1,000** rows from
**21** complete invoices. Selection is deterministic with seed
**8311** and includes **10** cancellation rows from
**5**
cancellation invoices. The minimum safeguard guarantees cancellation examples without
turning the sample into a cancellation-heavy population.
The database, PL/SQL package, tests, and dashboard use only these **1,000** rows.
The original workbook is retained locally only to make the deterministic selection
reproducible and is not loaded into Oracle or committed to the repository.
