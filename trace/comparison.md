# Phase VI TKPROF comparison

Both traces were captured on 1 December 2026 in
`I_202521SEN209_DEJOIE_RCM_DB` after loading the 1,000-row project dataset.

| Measure | Indexed invoice lookup | Cancellation analytics |
|---|---:|---:|
| Parse calls | 1 | 1 |
| Execute calls | 1 | 1 |
| Fetch calls | 2 | 2 |
| CPU seconds | 0.00 | 0.03 |
| Elapsed seconds | 0.00 | 0.12 |
| Physical reads | 0 | 0 |
| Consistent-read buffers | 3 | 1,549 |
| Rows returned | 1 | 15 |

The lookup used `UQ_INVOICE_NO` through an index unique scan and needed three consistent
reads. The analytics query joined 994 transaction lines from the normalized tables,
grouped 813 product codes, sorted the result for `DENSE_RANK`, and needed 1,549 consistent
reads. Both queries stayed in memory and completed quickly for this project size.

The raw analytics TKPROF file also records one transient `ORA-44201` parse entry followed
immediately by the successful measured statement. The comparison uses the successful
parse/execute/fetch block and preserves the raw output rather than hiding the event.

No change is necessary for 1,000 rows. If the transaction volume grows substantially, the
next improvement would be a refreshed product-cancellation summary or materialized view.
That would move repeated grouping work out of the interactive dashboard query while keeping
the source transaction tables normalized.
