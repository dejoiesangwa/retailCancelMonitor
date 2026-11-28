# Phase 0 research log

## Research question

How can an Oracle PL/SQL database preserve raw online retail transactions, distinguish
documented cancellations from sales, expose measurable data-quality problems, and
produce a simple monitoring interface without moving business rules into the UI?

## Sources and project use

### 1. UCI Online Retail dataset

- Citation: Chen, D. (2015). *Online Retail* [Dataset]. UCI Machine Learning
  Repository. <https://doi.org/10.24432/C5BW33>
- Official page: <https://archive.ics.uci.edu/dataset/352/online%2Bretail>
- Evidence used: 541,909 transaction lines, eight source fields, dates from 1 December
  2010 to 9 December 2011, and the documented rule that an invoice beginning with `C`
  indicates a cancellation. UCI lists a CC BY 4.0 license.
- Project decision: preserve the workbook unchanged, treat `C` as the source-defined
  cancellation signal, and do not infer product returns from another field. The database
  uses a deterministic 1,000-row subset containing complete invoices; the full workbook
  remains a local source archive and is never loaded.

### 2. Research review of e-commerce returns forecasting

- Citation: Karl, D. (2025). Forecasting e-commerce consumer returns: a systematic
  literature review. *Management Review Quarterly*, 75, 1601–1640.
  <https://doi.org/10.1007/s11301-024-00436-x>
- Evidence used: returns forecasting depends on reliable transaction and product data,
  while published work varies in data, targets, and methods.
- Project decision: the capstone focuses on trustworthy cancellation monitoring rather
  than claiming to predict future returns.

### 3. Product-return reason research

- Citation: Chen, Z., Yan, Z., Wang, L., & Liu, Y. (2024). Learning reasons for product
  returns on e-commerce. *Proceedings of the 7th Workshop on e-Commerce and NLP*.
  <https://aclanthology.org/2024.ecnlp-1.1/>
- Evidence used: return analysis can require text and reason information that transaction
  datasets do not contain.
- Project decision: do not invent cancellation reasons. The system reports what the UCI
  source supports: cancellations, quantities, products, dates, countries, and values.

### 4. Retail returns industry report

- Source: National Retail Federation and Happy Returns (2024), *2024 Consumer Returns
  in the Retail Industry*. <https://cdn.nrf.com/sites/default/files/2024-12/2024-Consumer-Returns-in%20the-Retail-Industry-Report_12.5.24.pdf>
- Evidence used: the report estimates that retailers expected returns equal to 16.9% of
  annual sales in 2024, demonstrating the business importance of return visibility.
- Caution: this is a survey-based industry estimate for a different population and year.
  It provides motivation only and is never applied to the UCI dataset.

### 5. Existing enterprise system

- Source: Oracle, *Retail Insights Cloud Service User Guide, Release 26.1*, Returns
  Analysis dashboard. <https://docs.oracle.com/en/industries/retail/retail-insights-cloud/26.1.201.0/rinug/G53022_01.pdf>
- Evidence used: commercial retail analytics products provide return-oriented dashboards
  and summaries.
- Project gap: an enterprise service is broader than this course project. This capstone
  demonstrates a transparent, small PL/SQL pipeline whose rules a student can inspect and
  explain line by line.

### 6. Oracle PL/SQL documentation

- Source: Oracle, *Database PL/SQL Language Reference, 21c*.
  <https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/index.html>
- Evidence used: packages, stored subprograms, cursors, exception handling, and triggers.
- Project decision: implement validation, cleaning, loading, summary functions, and audit
  rules in Oracle rather than in Python.

### 7. Python Oracle driver

- Source: Oracle, *python-oracledb documentation*.
  <https://python-oracledb.readthedocs.io/en/stable/>
- Evidence used: thin-mode connections, bind variables, `executemany`, and PL/SQL calls.
- Project decision: Python transports source rows to the text staging table and calls one
  packaged PL/SQL entry point.

### 8. Streamlit documentation

- Source: Streamlit, *Streamlit documentation*. <https://docs.streamlit.io/>
- Evidence used: Python data apps, filters, metrics, charts, and cached queries.
- Project decision: use a small Python UI instead of React so the project stays within the
  chosen languages and remains easy to demonstrate.

## Original contribution

The dataset and general topic are public. The original contribution is the specific
database design and traceable workflow: raw preservation, all-text staging, counted
quality issues, source-defined cancellation classification, normalized loading, protected
views, audit history, and a live integrity dashboard. The system does not claim a novel
research algorithm.
