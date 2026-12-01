-- Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
-- Project: Retail Cancellation Monitor | Phase VI upcoming-month holidays
SET ECHO ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

MERGE INTO holidays target
USING (
  SELECT DATE '2027-01-01' AS holiday_date, 'New Year''s Day' AS holiday_name FROM dual
  UNION ALL
  SELECT DATE '2027-01-02', 'Day after New Year''s Day' FROM dual
) source
ON (target.holiday_date = source.holiday_date)
WHEN MATCHED THEN UPDATE SET target.holiday_name = source.holiday_name
WHEN NOT MATCHED THEN
  INSERT (holiday_date, holiday_name, country_code)
  VALUES (source.holiday_date, source.holiday_name, 'RW');

COMMIT;

SELECT holiday_date, holiday_name, country_code
FROM holidays
ORDER BY holiday_date;
