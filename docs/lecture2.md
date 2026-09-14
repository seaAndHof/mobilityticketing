# Lecture 2: constraints and tests

## Integrity map

Constraints are in [`011_ticketing_integrity.sql`](../database/postgres/migrations/011_ticketing_integrity.sql). Rows 1–11 match the numbered writes in both test files.

| # | Invariant | Protection | Limitation | Rejected with |
| --- | --- | --- | --- | --- |
| 1 | Capacity is not negative | `trips_capacity_non_negative` | | 23514 |
| 2 | Reserved seats are between 0 and capacity | `trips_reserved_seats_valid` | Checks one row only | 23514 |
| 3 | A ticket refers to an existing user, trip and product | `tickets_user_fk`, `tickets_trip_fk`, `tickets_product_code_fk` | | 23503 |
| 4 | A ticket's validity ends no earlier than it starts | `tickets_validity_valid` | | 23514 |
| 5 | Ticket code is unique | `tickets_code_unique` | | 23505 |
| 6 | Statuses come from a known set | `tickets_status_valid`, `payments_status_valid` | Any status change is allowed | 23514 |
| 7 | Prices and amounts are not negative | `*_price_non_negative`, `payments_amount_non_negative` | | 23514 |
| 8 | A payment refers to an existing ticket | `payments_ticket_fk` | | 23503 |
| 9 | A gateway reference is recorded once | `payments_reference_unique` | | 23505 |
| 10 | A validation uses an existing ticket's id and code together | `validations_ticket_fk` | | 23503 |
| 11 | Currency is three capital letters | `*_currency_valid` | | 23514 |
| 12 | Two purchases cannot both take the last seat | None | Needs a transaction | |
| 13 | A payment taken by the gateway is always recorded | None | The gateway is outside the database | |

## Tests

```bash
docker compose down -v
docker compose up -d --wait
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/migrations/011_ticketing_integrity.sql
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/experiments/constraints_should_fail.sql
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/experiments/constraints_should_succeed.sql
```

[`constraints_should_fail.sql`](../database/postgres/experiments/constraints_should_fail.sql): all 11 writes are rejected (DETAIL lines left out):

```
ERROR:  new row for relation "trips" violates check constraint "trips_capacity_non_negative"
ERROR:  new row for relation "trips" violates check constraint "trips_reserved_seats_valid"
ERROR:  insert or update on table "tickets" violates foreign key constraint "tickets_trip_fk"
ERROR:  new row for relation "tickets" violates check constraint "tickets_validity_valid"
ERROR:  duplicate key value violates unique constraint "tickets_code_unique"
ERROR:  new row for relation "tickets" violates check constraint "tickets_status_valid"
ERROR:  new row for relation "products" violates check constraint "products_price_non_negative"
ERROR:  insert or update on table "payments" violates foreign key constraint "payments_ticket_fk"
ERROR:  duplicate key value violates unique constraint "payments_reference_unique"
ERROR:  insert or update on table "validations" violates foreign key constraint "validations_ticket_fk"
ERROR:  new row for relation "tickets" violates check constraint "tickets_currency_valid"
```

[`constraints_should_succeed.sql`](../database/postgres/experiments/constraints_should_succeed.sql): all writes succeed, and then they are rolled back:

```
BEGIN
UPDATE 1
UPDATE 1
INSERT 0 1
UPDATE 1
UPDATE 1
INSERT 0 1
INSERT 0 1
UPDATE 1
ROLLBACK
```

## Two rules

**Reserved seats never exceed capacity** (test 2)

- **Valid:** `update trips set reserved_seats = capacity where id = 'TRIP-M2-20260429-0800'` gives `UPDATE 1`.
- **Rejected:** `update trips set reserved_seats = capacity + 1 where id = 'TRIP-M2-20260429-0800'` violates `trips_reserved_seats_valid`.
- **Enforced by:** the CHECK constraint `trips_reserved_seats_valid` on `trips`.

**A validation's ticket id and code belong to the same ticket** (test 10)

- **Valid:** a validation for `TICKET-1` with its own code `CODE-M2-0001` gives `INSERT 0 1`.
- **Rejected:** `TICKET-1` with `CODE-5C-0001`, which is `TICKET-2`'s code, violates `validations_ticket_fk`.
- **Enforced by:** the foreign key `validations_ticket_fk` on `(ticket_id, ticket_code)` to `tickets (id, ticket_code)`.

## Boundary

The capacity check only looks at one trip row. Two purchases at the same time can both see one free seat and both sell it, and nothing checks that `reserved_seats` matches the number of tickets sold. The constraints don't prevent this; it needs a transaction.
