# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor
"""Profile the raw UCI Online Retail workbook and create a reproducible sample.

The source workbook is opened read-only and is never modified. Sampling is done at
invoice level so every selected invoice remains complete. The generated CSV keeps
the source values as text for loading into Oracle's all-text staging table.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
from collections import Counter, defaultdict
from datetime import date, datetime
from decimal import Decimal
from pathlib import Path
from typing import Any, Iterable

from openpyxl import load_workbook


EXPECTED_HEADERS = [
    "InvoiceNo",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "UnitPrice",
    "CustomerID",
    "Country",
]


def text_value(value: Any) -> str:
    """Return a stable, loader-friendly textual representation of an Excel value."""
    if value is None:
        return ""
    if isinstance(value, datetime):
        return value.strftime("%Y-%m-%d %H:%M:%S")
    if isinstance(value, date):
        return value.isoformat()
    if isinstance(value, bool):
        return "TRUE" if value else "FALSE"
    if isinstance(value, float):
        if value.is_integer():
            return str(int(value))
        return format(value, ".15g")
    if isinstance(value, Decimal):
        return format(value, "f")
    return str(value).strip()


def number_value(value: Any) -> Decimal | None:
    text = text_value(value)
    if not text:
        return None
    try:
        return Decimal(text)
    except Exception:
        return None


def parse_date_value(value: Any) -> datetime | None:
    if isinstance(value, datetime):
        return value
    if isinstance(value, date):
        return datetime.combine(value, datetime.min.time())
    text = text_value(value)
    if not text:
        return None
    for pattern in ("%Y-%m-%d %H:%M:%S", "%Y-%m-%d", "%m/%d/%Y %H:%M"):
        try:
            return datetime.strptime(text, pattern)
        except ValueError:
            continue
    return None


def stable_order(seed: int, invoice_no: str) -> str:
    return hashlib.sha256(f"{seed}|{invoice_no}".encode("utf-8")).hexdigest()


def iter_rows(workbook_path: Path) -> Iterable[tuple[int, tuple[Any, ...]]]:
    workbook = load_workbook(workbook_path, read_only=True, data_only=True)
    worksheet = workbook.active
    rows = worksheet.iter_rows(values_only=True)
    headers = [text_value(value) for value in next(rows)]
    if headers != EXPECTED_HEADERS:
        workbook.close()
        raise ValueError(
            "Unexpected workbook headers. "
            f"Expected {EXPECTED_HEADERS!r}, found {headers!r}."
        )
    try:
        for source_row_number, row in enumerate(rows, start=2):
            yield source_row_number, row
    finally:
        workbook.close()


def choose_invoices(
    invoice_rows: dict[str, int],
    cancellation_invoices: set[str],
    target_rows: int,
    minimum_cancellation_invoices: int,
    seed: int,
) -> tuple[list[str], int]:
    """Choose complete invoices whose combined row count equals target_rows exactly.

    Dynamic programming keeps the selection deterministic while enforcing both the exact
    row total and a small minimum number of cancellation invoices.
    """
    candidates = sorted(invoice_rows, key=lambda invoice: stable_order(seed, invoice))
    states: dict[tuple[int, int], tuple[str, ...]] = {(0, 0): ()}
    for invoice in candidates:
        row_count = invoice_rows[invoice]
        is_cancellation = 1 if invoice in cancellation_invoices else 0
        additions: dict[tuple[int, int], tuple[str, ...]] = {}
        for (current_rows, current_cancellations), selected in list(states.items()):
            new_rows = current_rows + row_count
            if new_rows > target_rows:
                continue
            new_cancellations = min(
                minimum_cancellation_invoices,
                current_cancellations + is_cancellation,
            )
            key = (new_rows, new_cancellations)
            if key not in states and key not in additions:
                additions[key] = (*selected, invoice)
        states.update(additions)
        target_key = (target_rows, minimum_cancellation_invoices)
        if target_key in states:
            break

    target_key = (target_rows, minimum_cancellation_invoices)
    if target_key not in states:
        raise ValueError(
            f"Could not select complete invoices totaling exactly {target_rows:,} rows "
            f"with at least {minimum_cancellation_invoices} cancellation invoices."
        )
    return list(states[target_key]), target_rows


def profile_and_sample(
    source: Path,
    output_dir: Path,
    target_rows: int,
    minimum_cancellation_invoices: int,
    seed: int,
) -> dict[str, Any]:
    output_dir.mkdir(parents=True, exist_ok=True)
    working_dir = output_dir.parent / "working"
    working_dir.mkdir(parents=True, exist_ok=True)
    profile_path = output_dir.parent / "source_profile.json"
    sample_path = output_dir / "retail_1000_rows.csv"
    manifest_path = working_dir / "sample_manifest.json"
    quality_path = working_dir / "source_quality_counts.csv"
    dataset_card_path = output_dir.parent / "dataset_card.md"

    counts: Counter[str] = Counter()
    countries: Counter[str] = Counter()
    invoices: set[str] = set()
    products: set[str] = set()
    customers: set[str] = set()
    cancellation_invoice_set: set[str] = set()
    invoice_rows: dict[str, int] = defaultdict(int)
    invoice_customers: dict[str, set[str]] = defaultdict(set)
    invoice_countries: dict[str, set[str]] = defaultdict(set)
    product_descriptions: dict[str, set[str]] = defaultdict(set)
    customer_countries: dict[str, set[str]] = defaultdict(set)
    duplicate_rows: Counter[tuple[str, ...]] = Counter()
    minimum_date: datetime | None = None
    maximum_date: datetime | None = None

    print(f"Profiling {source}", flush=True)
    for source_row_number, row in iter_rows(source):
        values = tuple(text_value(value) for value in row)
        (
            invoice_no,
            stock_code,
            description,
            quantity_text,
            invoice_date_text,
            unit_price_text,
            customer_id,
            country,
        ) = values
        counts["rows"] += 1
        duplicate_rows[values] += 1

        if not invoice_no:
            counts["missing_invoice_no"] += 1
        else:
            invoices.add(invoice_no)
            invoice_rows[invoice_no] += 1
        if not stock_code:
            counts["missing_stock_code"] += 1
        else:
            products.add(stock_code)
        if not description:
            counts["missing_description"] += 1
        elif stock_code:
            product_descriptions[stock_code].add(description)
        if not customer_id:
            counts["missing_customer_id"] += 1
        else:
            customers.add(customer_id)
            if country:
                customer_countries[customer_id].add(country)
        if not country:
            counts["missing_country"] += 1
        else:
            countries[country] += 1
        if invoice_no and customer_id:
            invoice_customers[invoice_no].add(customer_id)
        if invoice_no and country:
            invoice_countries[invoice_no].add(country)

        is_cancellation = invoice_no.upper().startswith("C")
        if is_cancellation:
            counts["cancellation_rows"] += 1
            cancellation_invoice_set.add(invoice_no)
        else:
            counts["sale_rows"] += 1

        quantity = number_value(quantity_text)
        if quantity is None:
            counts["invalid_quantity"] += 1
        else:
            if quantity <= 0:
                counts["nonpositive_quantity"] += 1
            if quantity < 0 and not is_cancellation:
                counts["negative_quantity_without_c_prefix"] += 1
            if quantity > 0 and is_cancellation:
                counts["c_prefix_with_positive_quantity"] += 1

        unit_price = number_value(unit_price_text)
        if unit_price is None:
            counts["invalid_unit_price"] += 1
        elif unit_price <= 0:
            counts["nonpositive_unit_price"] += 1

        invoice_date = parse_date_value(row[4])
        if invoice_date is None:
            counts["invalid_invoice_date"] += 1
        else:
            minimum_date = invoice_date if minimum_date is None else min(minimum_date, invoice_date)
            maximum_date = invoice_date if maximum_date is None else max(maximum_date, invoice_date)

        if counts["rows"] % 100_000 == 0:
            print(f"  profiled {counts['rows']:,} rows", flush=True)

    counts["exact_duplicate_rows_beyond_first"] = sum(
        count - 1 for count in duplicate_rows.values() if count > 1
    )
    counts["invoices_with_multiple_customers"] = sum(
        len(values) > 1 for values in invoice_customers.values()
    )
    counts["invoices_with_multiple_countries"] = sum(
        len(values) > 1 for values in invoice_countries.values()
    )
    counts["products_with_multiple_descriptions"] = sum(
        len(values) > 1 for values in product_descriptions.values()
    )
    counts["customers_with_multiple_countries"] = sum(
        len(values) > 1 for values in customer_countries.values()
    )

    selected_invoices, expected_sample_rows = choose_invoices(
        invoice_rows=invoice_rows,
        cancellation_invoices=cancellation_invoice_set,
        target_rows=target_rows,
        minimum_cancellation_invoices=minimum_cancellation_invoices,
        seed=seed,
    )
    selected_set = set(selected_invoices)

    print(
        f"Writing complete rows for {len(selected_invoices):,} invoices "
        f"(~{expected_sample_rows:,} rows)",
        flush=True,
    )
    written_rows = 0
    written_cancellation_rows = 0
    with sample_path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["source_row_number", *EXPECTED_HEADERS])
        for source_row_number, row in iter_rows(source):
            values = [text_value(value) for value in row]
            if values[0] not in selected_set:
                continue
            writer.writerow([source_row_number, *values])
            written_rows += 1
            if values[0].upper().startswith("C"):
                written_cancellation_rows += 1

    quality_keys = [
        "missing_invoice_no",
        "missing_stock_code",
        "missing_description",
        "missing_customer_id",
        "missing_country",
        "invalid_quantity",
        "nonpositive_quantity",
        "negative_quantity_without_c_prefix",
        "c_prefix_with_positive_quantity",
        "invalid_unit_price",
        "nonpositive_unit_price",
        "invalid_invoice_date",
        "exact_duplicate_rows_beyond_first",
        "invoices_with_multiple_customers",
        "invoices_with_multiple_countries",
        "products_with_multiple_descriptions",
        "customers_with_multiple_countries",
    ]
    with quality_path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["quality_measure", "count"])
        writer.writerows((key, counts[key]) for key in quality_keys)

    source_hash = hashlib.sha256(source.read_bytes()).hexdigest().upper()
    sample_hash = hashlib.sha256(sample_path.read_bytes()).hexdigest().upper()
    profile = {
        "source_file": source.name,
        "source_sha256": source_hash,
        "project_dataset_sha256": sample_hash,
        "worksheet_headers": EXPECTED_HEADERS,
        "row_count": counts["rows"],
        "distinct_invoice_count": len(invoices),
        "distinct_product_count": len(products),
        "distinct_customer_count": len(customers),
        "distinct_country_count": len(countries),
        "sale_row_count": counts["sale_rows"],
        "cancellation_row_count": counts["cancellation_rows"],
        "sale_invoice_count": len(invoices - cancellation_invoice_set),
        "cancellation_invoice_count": len(cancellation_invoice_set),
        "invoice_date_min": minimum_date.isoformat(sep=" ") if minimum_date else None,
        "invoice_date_max": maximum_date.isoformat(sep=" ") if maximum_date else None,
        "country_row_counts": dict(countries.most_common()),
        "quality_counts": {key: counts[key] for key in quality_keys},
    }
    profile_path.write_text(json.dumps(profile, indent=2), encoding="utf-8")

    manifest = {
        "method": (
            "Deterministic random invoice-level sample; all rows for each chosen "
            "invoice are retained, with a minimum cancellation-invoice safeguard."
        ),
        "seed": seed,
        "requested_exact_rows": target_rows,
        "requested_minimum_cancellation_invoices": minimum_cancellation_invoices,
        "actual_rows": written_rows,
        "actual_cancellation_rows": written_cancellation_rows,
        "actual_sale_rows": written_rows - written_cancellation_rows,
        "selected_invoice_count": len(selected_invoices),
        "selected_cancellation_invoice_count": sum(
            invoice in cancellation_invoice_set for invoice in selected_invoices
        ),
        "selected_invoice_numbers": selected_invoices,
        "source_sha256": source_hash,
    }
    manifest_path.write_text(json.dumps(manifest, indent=2), encoding="utf-8")

    quality_lines = "\n".join(
        f"| `{key}` | {counts[key]:,} |" for key in quality_keys
    )
    dataset_card = f"""# Dataset card

## Identity and provenance

- Dataset: UCI Machine Learning Repository, **Online Retail**
- UCI DOI: <https://doi.org/10.24432/C5BW33>
- License: Creative Commons Attribution 4.0 International (CC BY 4.0)
- Local source workbook: `data/raw/{source.name}` (gitignored; never loaded into Oracle)
- Source SHA-256: `{source_hash}`
- Project dataset: `data/raw/retail_1000_rows.csv`
- Project dataset SHA-256: `{sample_hash}`
- Preservation rule: the selected 1,000-row project CSV is committed unchanged.

## Full source structure

- Rows excluding the header: **{counts['rows']:,}**
- Columns: **{len(EXPECTED_HEADERS)}**
- Date range: **{minimum_date:%Y-%m-%d %H:%M:%S}** to **{maximum_date:%Y-%m-%d %H:%M:%S}**
- Distinct invoices: **{len(invoices):,}**
- Distinct products: **{len(products):,}**
- Distinct customers with an ID: **{len(customers):,}**
- Distinct countries: **{len(countries):,}**
- Sale rows: **{counts['sale_rows']:,}**
- Cancellation rows (`InvoiceNo` begins with `C`): **{counts['cancellation_rows']:,}**

## Measured quality conditions

These are source-workbook counts, not project-load counts. The machine-readable source
profile is in `data/source_profile.json`. The project CSV profile is in
`data/project_dataset_profile.json`.

| Measure | Count |
|---|---:|
{quality_lines}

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
**{written_rows:,}** rows from
**{len(selected_invoices):,}** complete invoices. Selection is deterministic with seed
**{seed}** and includes **{written_cancellation_rows:,}** cancellation rows from
**{sum(invoice in cancellation_invoice_set for invoice in selected_invoices):,}**
cancellation invoices. The minimum safeguard guarantees cancellation examples without
turning the sample into a cancellation-heavy population.
The database, PL/SQL package, tests, and dashboard use only these **{written_rows:,}** rows.
The original workbook is retained locally only to make the deterministic selection
reproducible and is not loaded into Oracle or committed to the repository.
"""
    dataset_card_path.write_text(dataset_card, encoding="utf-8")

    print(f"Profile written to {profile_path}", flush=True)
    print(f"Sample written to {sample_path} ({written_rows:,} rows)", flush=True)
    return profile


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--source",
        type=Path,
        default=Path("data/raw/Online Retail.xlsx"),
        help="Path to the unmodified Online Retail workbook.",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("data/raw"),
        help="Directory for the immutable 1,000-row project CSV.",
    )
    parser.add_argument("--target-rows", type=int, default=1_000)
    parser.add_argument("--minimum-cancellation-invoices", type=int, default=5)
    parser.add_argument("--seed", type=int, default=8_311)
    args = parser.parse_args()
    profile_and_sample(
        source=args.source.resolve(),
        output_dir=args.output_dir.resolve(),
        target_rows=args.target_rows,
        minimum_cancellation_invoices=args.minimum_cancellation_invoices,
        seed=args.seed,
    )


if __name__ == "__main__":
    main()
