-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI invoice consistency trigger
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE TRIGGER trg_invoice_type_guard
BEFORE INSERT OR UPDATE OF invoice_no, transaction_type ON invoice
FOR EACH ROW
BEGIN
  IF UPPER(:NEW.invoice_no) LIKE 'C%' AND :NEW.transaction_type <> 'CANCELLATION' THEN
    RAISE_APPLICATION_ERROR(
      -20020,
      'A C-prefixed invoice number must have transaction type CANCELLATION.'
    );
  ELSIF UPPER(:NEW.invoice_no) NOT LIKE 'C%' AND :NEW.transaction_type <> 'SALE' THEN
    RAISE_APPLICATION_ERROR(
      -20021,
      'A non-C-prefixed invoice number must have transaction type SALE.'
    );
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    RAISE;
END;
/

SHOW ERRORS TRIGGER trg_invoice_type_guard
