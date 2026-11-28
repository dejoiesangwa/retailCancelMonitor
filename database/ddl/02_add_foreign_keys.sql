-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Phase IV: Referential integrity
SET ECHO ON
SET FEEDBACK ON
SET VERIFY ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER TABLE stg_retail_transaction ADD CONSTRAINT fk_stg_batch
  FOREIGN KEY (batch_id) REFERENCES load_batch (batch_id)
  ON DELETE CASCADE ENABLE VALIDATE;

ALTER TABLE data_quality_issue ADD CONSTRAINT fk_dqi_stage
  FOREIGN KEY (stage_row_id) REFERENCES stg_retail_transaction (stage_row_id)
  ON DELETE CASCADE ENABLE VALIDATE;

ALTER TABLE etl_cleaning_log ADD CONSTRAINT fk_ecl_batch
  FOREIGN KEY (batch_id) REFERENCES load_batch (batch_id)
  ON DELETE CASCADE ENABLE VALIDATE;

-- Optional customer link: deleting a customer preserves the invoice but removes its ID.
ALTER TABLE invoice ADD CONSTRAINT fk_invoice_customer
  FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
  ON DELETE SET NULL ENABLE VALIDATE;

-- Oracle's omitted ON DELETE clause is NO ACTION: referenced country must remain.
ALTER TABLE invoice ADD CONSTRAINT fk_invoice_country
  FOREIGN KEY (country_id) REFERENCES country (country_id)
  ENABLE VALIDATE;

ALTER TABLE invoice ADD CONSTRAINT fk_invoice_batch
  FOREIGN KEY (source_batch_id) REFERENCES load_batch (batch_id)
  ENABLE VALIDATE;

-- Invoice lines have no meaning without their parent invoice.
ALTER TABLE invoice_item ADD CONSTRAINT fk_item_invoice
  FOREIGN KEY (invoice_id) REFERENCES invoice (invoice_id)
  ON DELETE CASCADE ENABLE VALIDATE;

-- Product history must not be silently removed while it is referenced.
ALTER TABLE invoice_item ADD CONSTRAINT fk_item_product
  FOREIGN KEY (product_id) REFERENCES product (product_id)
  ENABLE VALIDATE;

-- Oracle does not implement ON UPDATE CASCADE. This project uses stable primary keys;
-- any legitimate key correction must be performed deliberately in a transaction.
