# Results

| Data size | Read | Executed reads | Route entities | Trip entities |
| --- | --- | ---: | ---: | ---: |
| 4 routes / 9 trips | Lazy baseline | 5 | 4 | 9 |
| 4 routes / 9 trips | Live board | 1 | 0 | 0 |
| 200 routes / 100,000 trips | Lazy baseline | 201 | 200 | 100,000 |
| 200 routes / 100,000 trips | Live board | 1 | 0 | 0 |

The baseline first reads the routes and then runs one query per route to get its trips. The live board does it all in one query:

```sql
SELECT r.id, r.short_name, (
    SELECT count(*)::int FROM lab07.trips AS t
    WHERE r.id = t.route_id AND t.status = 'Scheduled'
      AND t.scheduled_departure_utc >= @from AND t.scheduled_departure_utc < @to), (
    SELECT min(t0.scheduled_departure_utc) FROM lab07.trips AS t0
    WHERE r.id = t0.route_id AND t0.status = 'Scheduled'
      AND t0.scheduled_departure_utc >= @from AND t0.scheduled_departure_utc < @to)
FROM lab07.routes AS r
ORDER BY r.id
```

Running either read from the [lab README](../../../README.md) writes its full SQL to `logs/`.

## Changes and published plans

I ran the command sequence in the [lab README](../../../README.md):

- Booking `T201` twice gave `Booked`, then `AlreadyBooked` with the same receipt.
- After cancelling `T102` and renaming R1, the live board showed City Ring, 1 trip, next at 06:20.
- Booking the cancelled `T102` was rejected.
- The `morning` plan still showed City Loop, 2 trips, 06:00. The new plan `revised` showed the changes.

## Tests

The supplied tests pass: 9 starter and 38 acceptance, including the booking, retry and rollback cases.
