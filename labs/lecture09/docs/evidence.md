# The last seat

The booking function is in [book.sql](../sql/book.sql).

## Run

```sh
docker compose up -d --wait postgres
docker compose exec -T postgres bash /lab/run.sh reset
docker compose exec -T postgres bash /lab/run.sh check
```

`check` passes. It covers full, cancelled and missing trips, repeated requests and rollback.

## Competing requests

I opened two `psql` sessions, A and B, as described in the [lab README](../README.md), at `READ COMMITTED`, and reset before each test. `T-LAST` has one seat.

| Test | Order | B waits? | Result | Bookings / reserved seats |
| --- | --- | --- | --- | --- |
| Unsafe scripts | Both read, then A writes and commits, then B | No | Both book | 2 / 1 |
| My function, A commits | A calls `book`, B calls `book`, A commits | Yes, for A's lock on the trip | B fails with `P0001`, full or cancelled | 1 / 1 |
| My function, A rolls back | As above, A rolls back | Yes | B gets the seat | 1 / 1 |

For my function, the call in each session was `SELECT lab09.book('request-A', 'passenger-A', 'T-LAST');`, with `B` in place of `A` in the second.

## Explanation

In the unsafe version both sessions see a free seat, and both book it based on what they read earlier.

My function checks and takes the seat in the same `UPDATE`. It only adds one to `reserved_seats` if the trip is scheduled and not full. The second booking has to wait for the first one, and then PostgreSQL checks the condition again with the new value. If the trip is full, the function raises an error, and the booking row it inserted is rolled back.

A repeated request returns the original booking ID, because `request_id` is unique.
