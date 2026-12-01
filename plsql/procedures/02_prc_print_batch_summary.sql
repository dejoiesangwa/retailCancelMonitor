-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase V explicit-cursor report procedure
SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE PROCEDURE prc_print_batch_summary(
  p_batch_id IN load_batch.batch_id%TYPE
) AUTHID DEFINER IS
BEGIN
  pkg_retail_monitor.print_batch_summary(p_batch_id);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20302, 'Batch-summary procedure failed: ' || SQLERRM);
END prc_print_batch_summary;
/

SHOW ERRORS PROCEDURE prc_print_batch_summary
