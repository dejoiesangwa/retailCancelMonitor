# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor
"""Profile the exact 1,000-row CSV used by the project and Oracle loader."""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
from collections import Counter, defaultdict
from pathlib import Path

from profile_and_sample import number_value, parse_date_value


def profile_csv(csv_path: Path, output_path: Path, quality_path: Path) -> dict[str, object]:
    counts: Counter[str] = Counter()
    countries: Counter[str] = Counter()
    invoices: set[str] = set()
    cancellation_invoices: set[str] = set()
    products: set[str] = set()
    customers: set[str] = set()
    duplicates: Counter[tuple[str, ...]] = Counter()
    invoice_customers: dict[str, set[str]] = defaultdict(set)
    invoice_countries: dict[str, set[str]] = defaultdict(set)
    product_descriptions: dict[str, set[str]] = defaultdict(set)
    customer_countries: dict[str, set[str]] = defaultdict(set)
    minimum_date = None
    maximum_date = None

    with csv_path.open("r", newline="", encoding="utf-8-sig") as handle:
        reader = csv.DictReader(handle)
        required = [
            "source_row_number", "InvoiceNo", "StockCode", "Description", "Quantity",
            "InvoiceDate", "UnitPrice", "CustomerID", "Country",
        ]
        if reader.fieldnames != required:
            raise ValueError(f"Unexpected headers: {reader.fieldnames!r}")

        for row in reader:
            invoice_no = row["InvoiceNo"].strip()
            stock_code = row["StockCode"].strip()
            description = row["Description"].strip()
            quantity_text = row["Quantity"].strip()
            date_text = row["InvoiceDate"].strip()
            price_text = row["UnitPrice"].strip()
            customer_id = row["CustomerID"].strip()
            country = row["Country"].strip()
            values = (
                invoice_no, stock_code, description, quantity_text, date_text,
                price_text, customer_id, country,
            )
            counts["rows"] += 1
            duplicates[values] += 1

            if invoice_no:
                invoices.add(invoice_no)
            else:
                counts["missing_invoice_no"] += 1
            if stock_code:
                products.add(stock_code)
            else:
                counts["missing_stock_code"] += 1
            if description:
                product_descriptions[stock_code].add(description)
            else:
                counts["missing_description"] += 1
            if customer_id:
                customers.add(customer_id)
                customer_countries[customer_id].add(country)
                invoice_customers[invoice_no].add(customer_id)
            else:
                counts["missing_customer_id"] += 1
            if country:
                countries[country] += 1
                invoice_countries[invoice_no].add(country)
            else:
                counts["missing_country"] += 1

            is_cancellation = invoice_no.upper().startswith("C")
            if is_cancellation:
                counts["cancellation_rows"] += 1
                cancellation_invoices.add(invoice_no)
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

            price = number_value(price_text)
            if price is None:
                counts["invalid_unit_price"] += 1
            elif price <= 0:
                counts["nonpositive_unit_price"] += 1

            invoice_date = parse_date_value(date_text)
            if invoice_date is None:
                counts["invalid_invoice_date"] += 1
            else:
                minimum_date = invoice_date if minimum_date is None else min(minimum_date, invoice_date)
                maximum_date = invoice_date if maximum_date is None else max(maximum_date, invoice_date)

    counts["exact_duplicate_rows_beyond_first"] = sum(
        count - 1 for count in duplicates.values() if count > 1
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

    quality_keys = [
        "missing_invoice_no", "missing_stock_code", "missing_description",
        "missing_customer_id", "missing_country", "invalid_quantity",
        "nonpositive_quantity", "negative_quantity_without_c_prefix",
        "c_prefix_with_positive_quantity", "invalid_unit_price",
        "nonpositive_unit_price", "invalid_invoice_date",
        "exact_duplicate_rows_beyond_first", "invoices_with_multiple_customers",
        "invoices_with_multiple_countries", "products_with_multiple_descriptions",
        "customers_with_multiple_countries",
    ]
    profile = {
        "project_dataset_file": csv_path.as_posix(),
        "project_dataset_sha256": hashlib.sha256(csv_path.read_bytes()).hexdigest().upper(),
        "row_count": counts["rows"],
        "distinct_invoice_count": len(invoices),
        "sale_invoice_count": len(invoices - cancellation_invoices),
        "cancellation_invoice_count": len(cancellation_invoices),
        "distinct_product_count": len(products),
        "distinct_customer_count": len(customers),
        "distinct_country_count": len(countries),
        "sale_row_count": counts["sale_rows"],
        "cancellation_row_count": counts["cancellation_rows"],
        "invoice_date_min": minimum_date.isoformat(sep=" ") if minimum_date else None,
        "invoice_date_max": maximum_date.isoformat(sep=" ") if maximum_date else None,
        "country_row_counts": dict(countries.most_common()),
        "quality_counts": {key: counts[key] for key in quality_keys},
    }
    output_path.write_text(json.dumps(profile, indent=2), encoding="utf-8")
    with quality_path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["quality_measure", "count"])
        writer.writerows((key, counts[key]) for key in quality_keys)
    return profile


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--csv", type=Path, default=Path("data/raw/retail_1000_rows.csv"))
    parser.add_argument("--output", type=Path, default=Path("data/project_dataset_profile.json"))
    parser.add_argument(
        "--quality-output",
        type=Path,
        default=Path("data/working/project_data_quality_counts.csv"),
    )
    args = parser.parse_args()
    profile = profile_csv(args.csv, args.output, args.quality_output)
    print(json.dumps(profile, indent=2))


if __name__ == "__main__":
    main()
