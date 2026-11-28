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

## Remaining decisions that require the student

1. **Student ID and group.** These determine the required PDB name, SQL header values, and
   EM Express port. Guessing them would create invalid Phase III evidence.
2. **Published process link.** Phase I requests a published editable diagram link. The
   editable Mermaid source is ready, but publication must use an approved student account.
3. **Future Phase V–VII instructions.** The current package and triggers form a clean base,
   but their exact rubric cannot be assumed until the lecturer releases it.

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
