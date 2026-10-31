# Departure search

Times are the median of five runs, with the range. Buffers were all cache hits. [plans.txt](plans.txt) has the median run's plan for each row.

| Route | Version | Median ms (range) | Buffers | What the plan does |
| --- | --- | --- | ---: | --- |
| R-7 | Baseline | 7.382 (6.673–10.167) | 1007 | Reads all trips, filters, sorts |
| R-7 | Rewritten query | 4.754 (4.684–5.040) | 1007 | The same, but cheaper filtering |
| R-7 | Route-only index | 1.444 (1.218–1.655) | 1011 | Finds all R-7 trips, then filters and sorts |
| R-7 | Chosen index | 0.086 (0.078–0.110) | 23 | Reads 20 rows already in order |
| R-0 | Baseline | 12.152 (11.297–12.605) | 1007 | Reads all trips, filters, sorts |
| R-0 | Rewritten query | 5.538 (4.974–5.716) | 1007 | The same, but cheaper filtering |
| R-0 | Route-only index | 4.376 (4.270–4.855) | 1007 | Ignores the index and reads all trips |
| R-0 | Chosen index | 0.114 (0.101–0.182) | 24 | Reads 20 rows already in order |

## What I changed

The [new query](../queries/candidate.sql) compares the departure time to the start and end of the day. The old one converted every row to a date first, which meant an index couldn't be used.

## Which index

I keep the [index](../queries/indexes.sql) on `(route_id, scheduled_departure_utc, id)` for scheduled trips only. The rows come out of the index already in the right order, so PostgreSQL doesn't need to sort them.

I also tried an index on just `route_id`. It is much smaller (832 kB, the other is 4408 kB), but it still reads all days for the route, and on the busy route R-0 PostgreSQL doesn't use it at all.

The downside is that the index has to be updated when trips are added, rescheduled or cancelled.

## Reproduce

Run the commands in the [lab README](../README.md). `run.sh check` passes for both routes. To test the route-only index, run `reset`, then put `create index trips_route_idx on lab08.trips (route_id);` in `queries/indexes.sql` in place of the chosen index.
