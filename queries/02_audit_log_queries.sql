-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI audit-log queries
SET ECHO ON
SET FEEDBACK ON
SET LINESIZE 240
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT Allowed and denied attempts by table and operation
SELECT table_name,
       operation_type,
       action_result,
       COUNT(*) AS attempt_count
FROM audit_log
GROUP BY table_name, operation_type, action_result
ORDER BY table_name, operation_type, action_result;

PROMPT Most recent denied attempts
SELECT audit_id,
       changed_by,
       table_name,
       operation_type,
       record_key,
       action_result,
       action_message,
       TO_CHAR(changed_at, 'YYYY-MM-DD HH24:MI:SS') AS changed_at
FROM audit_log
WHERE action_result = 'DENIED'
ORDER BY audit_id DESC
FETCH FIRST 20 ROWS ONLY;
