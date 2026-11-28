-- Student: Dejoie Sangwa | ID: REPLACE_WITH_STUDENT_ID | Group: REPLACE_WITH_GROUP
-- Project: Retail Cancellation Monitor | Validate, clean, and load latest batch
SET SERVEROUTPUT ON
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  l_batch_id load_batch.batch_id%TYPE;
BEGIN
  SELECT MAX(batch_id) INTO l_batch_id
  FROM load_batch
  WHERE status = 'STAGED';

  IF l_batch_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20010, 'No STAGED load batch is available.');
  END IF;

  pkg_retail_monitor.process_batch(l_batch_id);
  pkg_retail_monitor.print_batch_summary(l_batch_id);
END;
/
