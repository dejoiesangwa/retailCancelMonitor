-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase V batch transaction procedure
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PROCEDURE prc_process_retail_batch(
  p_batch_id IN load_batch.batch_id%TYPE,
  p_status   OUT load_batch.status%TYPE
) AUTHID DEFINER IS
BEGIN
  pkg_retail_monitor.process_batch(p_batch_id);
  SELECT status INTO p_status
  FROM load_batch
  WHERE batch_id = p_batch_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20301, 'Batch was not found: ' || p_batch_id);
  WHEN OTHERS THEN
    RAISE;
END prc_process_retail_batch;
/

SHOW ERRORS PROCEDURE prc_process_retail_batch
