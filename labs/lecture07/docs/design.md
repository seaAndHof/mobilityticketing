# Design

- Live board: one query on `routes` and `trips`.
- Book: lock the request ID and return the old receipt if there is one. Otherwise lock the trip, check that it is scheduled and insert into `bookings`.
- Cancel: lock the trip and change its status.
- Rename: update `routes`.
- Publish: in one transaction, lock the plan ID, check if it already exists, read the live board and insert into `published_plans`.
- Read a plan: one read from `published_plans`.

## Live board

I looked at two options. The first is to calculate the board every time it is read, with one query that counts the scheduled trips per route and finds the next departure. The second is to keep a summary table and read from that.

The summary table is faster to read, but every cancellation, rename and new trip would have to update it too, and I would have to decide the time windows up front. I chose to calculate on each read. It works for any time window and changes show up right away, but the counting is repeated on every read.

## Published plans

A published plan shouldn't change later, so I save the rows as JSON. Reading it doesn't touch `routes` or `trips`. The downside is that the data is duplicated and harder to query.

Booking and cancelling both lock the trip row, so a trip can't be booked while it is being cancelled. If publishing fails, the transaction is rolled back and nothing is saved.
