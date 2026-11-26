# Compulsory Assignment 2 review guide

## Setup

You need Docker with Compose, and the .NET 8 SDK for lecture 6. Lectures 5 and 6 run from the repository root. Lectures 7 to 9 run from their own folder and each has its own database. Setup, run and reset commands are in the files below.

| Topic | Code | Notes and evidence |
| --- | --- | --- |
| NoSQL (L5) | [search.js](database/mongodb/lecture05/search.js), [updates.js](database/mongodb/lecture05/updates.js) | [Document model, boundary and a change](docs/lecture5.md) |
| Key-value stores (L6) | [Program.cs](database/redis/lecture06/CacheLab/Program.cs) | [Cache results, freshness and failures](docs/lecture6.md) |
| Route overview (L7) | [Queries](labs/lecture07/src/MobilityTicketing.Lecture07/Queries/BoardQueries.cs), [commands](labs/lecture07/src/MobilityTicketing.Lecture07/Commands/TripCommands.cs), [tests](labs/lecture07/tests/MobilityTicketing.Lecture07.Tests), [setup](labs/lecture07/README.md) | [Design](labs/lecture07/docs/design.md), [measurements](labs/lecture07/docs/evidence/lecture07/README.md) |
| Query optimization (L8) | [Query](labs/lecture08/queries/candidate.sql), [index](labs/lecture08/queries/indexes.sql), [setup](labs/lecture08/README.md) | [Measurements and plans](labs/lecture08/docs/evidence.md) |
| Transactions (L9) | [book.sql](labs/lecture09/sql/book.sql), [setup](labs/lecture09/README.md) | [Competing requests](labs/lecture09/docs/evidence.md) |

## Two decisions

1. For the departure search I chose `(route_id, scheduled_departure_utc, id)` for scheduled trips only, instead of an index on `route_id` alone. The search is for one route on one day, sorted by time, and the index is built the same way. On the busiest route it took 0.114 ms compared to 4.376 ms. The downside is that it is bigger and makes writes a bit slower. [Evidence](labs/lecture08/docs/evidence.md)
2. For the last seat I use an `UPDATE` that only succeeds if there is room, instead of checking first and booking after. With a check first, two passengers can both see the last seat as free. [Evidence](labs/lecture09/docs/evidence.md)

## One limitation

If a search reads MongoDB just before a trip is cancelled, it can save the old result in Redis after I have deleted the key. The old result then stays until it expires. I would try to reproduce this by adding a delay to the search, and then see if a version number in the key fixes it. [Background](docs/lecture6.md)

---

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
