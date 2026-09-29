# Compulsory Assignment 1 review guide

## Lecture 1: Introduction to Databases

- [Workload map](docs/lecture1.md#workload-map)
- [Relational model](docs/lecture1.md#relational-model)
- [Schema](database/postgres/init/001_relational_baseline.sql)
- [Seed data](database/postgres/init/002_seed.sql)
- [Queries](database/postgres/003_queries.sql.example) and [results](docs/lecture1.md#queries)
- [Modelling choice](docs/lecture1.md#modelling-choice)

## Lecture 2: SQL Operations

- [Integrity map](docs/lecture2.md#integrity-map)
- [Constraint migration](database/postgres/migrations/011_ticketing_integrity.sql)
- [Failed writes](database/postgres/experiments/constraints_should_fail.sql), [successful writes](database/postgres/experiments/constraints_should_succeed.sql) and [results](docs/lecture2.md#tests)
- [Two rules](docs/lecture2.md#two-rules)
- [Boundary](docs/lecture2.md#boundary)

## Lecture 3: SQL Programmability

- [Reporting query](database/postgres/queries/base_revenue.sql) and [function](database/postgres/migrations/020_reporting_function.sql)
- [Trigger](database/postgres/migrations/021_daily_revenue_trigger.sql) and [materialised view](database/postgres/migrations/022_daily_captured_revenue.sql)
- [Experiment](database/postgres/experiments/reporting_cases.sql) and [results](docs/lecture3.md#results)
- [Stale and incorrect result](docs/lecture3.md#a-stale-and-an-incorrect-result)
- [Responsibility decision](docs/lecture3.md#decision)

## Lecture 4: Schema Migration

- Migrations: [030 expand](database/postgres/migrations/030_expand_product_identity.sql), [031 backfill](database/postgres/migrations/031_backfill_ticket_product.sql), [032 require](database/postgres/migrations/032_require_ticket_product.sql)
- [Old reader](database/postgres/experiments/lecture04/old_reader.sql), [old writer](database/postgres/experiments/lecture04/old_writer.sql), [new reader](database/postgres/experiments/lecture04/new_reader.sql), [new writer](database/postgres/experiments/lecture04/new_writer.sql)
- [Compatibility checks](docs/lecture4.md#compatibility)
- [Overlap](docs/lecture4.md#2-compatible-overlap), [backfill](docs/lecture4.md#3-backfill), [late old writer](docs/lecture4.md#4-a-late-old-writer), [checks before removing product_code](docs/lecture4.md#5-checks-before-removing-product_code)
- [Ticket prices and currencies unchanged](docs/lecture4.md#6-prices-and-currencies-are-unchanged)

## Two decisions

1. The `route_stops` key is `(route_id, stop_sequence)`, not `(route_id, stop_id)`, because a route may visit the same stop twice. [Evidence](docs/lecture1.md#modelling-choice)
2. Reports use the function, not the trigger table or the view, because the function is always correct after refunds. [Evidence](docs/lecture3.md#a-stale-and-an-incorrect-result)

## Open question

How do we stop two purchases made at the same time from both taking the last seat? [Boundary](docs/lecture2.md#boundary)
