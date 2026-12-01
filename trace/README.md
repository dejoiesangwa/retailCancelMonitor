# SQL Trace and TKPROF evidence

`01_trace_lookup.sql` traces an indexed invoice lookup. `02_trace_analytics.sql` traces a
grouped cancellation analysis with `DENSE_RANK`. Run each script in a separate SQL*Plus
session, locate the trace files containing `RCM_LOOKUP` and `RCM_ANALYTICS`, and format them:

```powershell
tkprof <lookup_trace.trc> trace/lookup_tkprof.txt sort=exeela,fchela
tkprof <analytics_trace.trc> trace/analytics_tkprof.txt sort=exeela,fchela
```

The committed TKPROF files are the assessed evidence. `comparison.md` records parse,
execute, fetch, row, disk, query, current, and elapsed differences using those outputs.
