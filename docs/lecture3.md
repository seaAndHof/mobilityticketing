# Lecture 3: reporting experiment and comparison

Four ways to get daily captured revenue:

| Approach | File |
| --- | --- |
| Base-table query | [`base_revenue.sql`](../database/postgres/queries/base_revenue.sql) |
| Function | [`020_reporting_function.sql`](../database/postgres/migrations/020_reporting_function.sql) |
| Trigger-maintained table | [`021_daily_revenue_trigger.sql`](../database/postgres/migrations/021_daily_revenue_trigger.sql) |
| Materialized view | [`022_daily_captured_revenue.sql`](../database/postgres/migrations/022_daily_captured_revenue.sql) |

## Run

```bash
docker compose down -v
docker compose up -d --wait
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/migrations/011_ticketing_integrity.sql
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/migrations/020_reporting_function.sql
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/migrations/021_daily_revenue_trigger.sql
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/migrations/022_daily_captured_revenue.sql
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/experiments/reporting_cases.sql
```

[`reporting_cases.sql`](../database/postgres/experiments/reporting_cases.sql) runs the six cases and prints all four results after each one. At the end it refreshes the view and rebuilds the trigger table.

## Results

OP-METRO on 2026-04-29, as amount / number of payments:

| After | Query | Function | View | Trigger |
| --- | --- | --- | --- | --- |
| Start | 36 / 1 | 36 / 1 | 36 / 1 | 36 / 1 |
| 1. Captured payment of 36 | 72 / 2 | 72 / 2 | 36 / 1 | 72 / 2 |
| 2. Failed payment of 50 | 72 / 2 | 72 / 2 | 36 / 1 | 72 / 2 |
| 3. Failed changed to captured | 122 / 3 | 122 / 3 | 36 / 1 | 72 / 2 |
| 4. Captured changed to refunded | 86 / 2 | 86 / 2 | 36 / 1 | 72 / 2 |
| 5. Payment deleted | 36 / 1 | 36 / 1 | 36 / 1 | 72 / 2 |
| 6. Duplicate reference (rejected) | 36 / 1 | 36 / 1 | 36 / 1 | 72 / 2 |
| Refresh view | 36 / 1 | 36 / 1 | 36 / 1 | 72 / 2 |
| Rebuild trigger table | 36 / 1 | 36 / 1 | 36 / 1 | 36 / 1 |

## A stale and an incorrect result

After case 4:

```
 approach | amount | payments
----------+--------+----------
 query    |  86.00 |        2
 function |  86.00 |        2
 view     |  36.00 |        1
 trigger  |  72.00 |        2
```

The base-table query reads `payments` directly, so 86 / 2 is correct.

- **The view is stale.** It changes only when it is refreshed. `refresh materialized view daily_captured_revenue;` corrects it.
- **The trigger table is wrong.** It changes only when a captured payment is inserted, so it missed the change in case 3 and the refund in case 4. Deleting its rows and recalculating them from `payments` corrects it, as at the end of `reporting_cases.sql`.

## Decision

Reports use the function. Reports may be a little late, but they must be right after refunds and corrections, and the function always reads `payments`. If reports become slow, use the view with a scheduled refresh instead.
