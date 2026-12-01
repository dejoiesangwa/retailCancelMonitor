-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase IV: Indexes
SET ECHO ON
SET FEEDBACK ON
SET VERIFY ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@@database/project_config.sql

CREATE INDEX idx_stg_batch_status
  ON stg_retail_transaction (batch_id, row_status)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_dqi_stage
  ON data_quality_issue (stage_row_id)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_ecl_batch
  ON etl_cleaning_log (batch_id)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_invoice_customer
  ON invoice (customer_id)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_invoice_country_date
  ON invoice (country_id, invoice_date)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_invoice_batch
  ON invoice (source_batch_id)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_item_invoice
  ON invoice_item (invoice_id)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_item_product
  ON invoice_item (product_id)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_audit_result_time
  ON audit_log (action_result, changed_at)
  TABLESPACE &index_tablespace;

CREATE INDEX idx_audit_user_time
  ON audit_log (changed_by, changed_at)
  TABLESPACE &index_tablespace;

-- A case-insensitive unique function-based index prevents spelling variants that
-- differ only by letter case. It complements the ordinary named unique constraint.
CREATE UNIQUE INDEX uix_country_name_ci
  ON country (LOWER(country_name))
  TABLESPACE &index_tablespace;

BEGIN
  DBMS_STATS.GATHER_SCHEMA_STATS(USER, cascade => TRUE);
END;
/
