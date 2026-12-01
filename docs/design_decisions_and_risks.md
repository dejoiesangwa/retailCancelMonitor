# Design decisions and open risks

## Decisions already fixed

- Project name: **Retail Cancellation Monitor**.
- The main subject is cancellation monitoring, not return prediction.
- `InvoiceNo` beginning with `C` is the only cancellation definition because the source
  documentation specifies it.
- Oracle PL/SQL owns validation, cleaning, classification, normalized loading, reusable
  summaries, exceptions, and triggers.
- Python owns workbook profiling, deterministic sampling, staging transport, and the UI.
- Streamlit replaces React. One Python UI keeps the project smaller and easier to explain.
- Missing `CustomerID` remains null. No artificial customer row is created.
- The original workbook is immutable; all transformations begin in derived files or Oracle
  staging.
- Sampling keeps complete invoices and uses a documented fixed seed.

## Final decisions

1. Student identity is Dejoie Sangwa, `202521SEN209`, Group `I`.
2. The final PDB is `i_202521sen209_dejoie_rcm_db` and the EM Express port is `5509`.
3. GitHub hosts the editable Mermaid and diagrams.net sources used for the published
   business-process link.
4. Phase V–VII requirements are implemented and verified without expanding the project
   beyond Oracle PL/SQL, a small Python loader, and a small Python dashboard.

## Risks and responses

| Risk | Consequence | Response |
|---|---|---|
| Confusing cancellations with product returns | Unsupported claims | Use “cancellation” throughout; research about returns supplies motivation only |
| Sample statistics treated as full-population results | Misleading rate | Label the deterministic sample and retain the full profile separately |
| Python contains business rules | Weak PL/SQL focus | Python transports text and calls the package; Oracle rules remain authoritative |
| Direct loading bypasses evidence | Lost lineage | All source rows enter `STG_RETAIL_TRANSACTION` with batch and source row number |
| Duplicate deletion hides source condition | Weak auditability | Mark later exact copies `DUPLICATE` and record an issue count |
| Product descriptions vary by stock code | False assumption of perfect product master | Preserve all raw descriptions in staging and document deterministic normalized choice |
| Weak lab password is reused elsewhere | Security exposure | Use lecturer's password only for local lab PDB and never commit credentials |
| Later rubric changes | Rework | Keep numbered, modular scripts and compare every new phase with this design |
