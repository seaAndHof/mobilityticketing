# Lecture 1: model, workload map and queries

## Workload map

| Workload | Read or write | Must be fast | May be stale |
| --- | --- | --- | --- |
| Journey search | Read | Yes | A little |
| Ticket purchase | Read, then write | No | No |
| Ticket validation | Read, then write | Yes | No |
| Timetable maintenance | Write | No | Search may see changes later |
| Real-time availability | Read | Yes | For search, not for purchase |
| Reporting | Read | No | Yes |

## Relational model

```mermaid
erDiagram
    OPERATOR ||--o{ ROUTE : runs
    ROUTE ||--o{ ROUTE_STOP : has
    STOP ||--o{ ROUTE_STOP : "is on"
    ROUTE ||--o{ TRIP : has

    OPERATOR {
        text id PK
    }
    ROUTE {
        text id PK
        text operator_id FK
    }
    STOP {
        text id PK
    }
    ROUTE_STOP {
        text route_id PK, FK
        int stop_sequence PK
        text stop_id FK
    }
    TRIP {
        text id PK
        text route_id FK
    }
```

## Queries

```bash
docker compose down -v
docker compose up -d
docker compose exec -T postgres psql -U mobility -d mobility < database/postgres/003_queries.sql.example
```

```
          id           | scheduled_departure_utc |  status
-----------------------+-------------------------+-----------
 TRIP-M2-20260429-0800 | 2026-04-29 08:00:00+00  | Scheduled
 TRIP-M2-20260429-1200 | 2026-04-29 12:00:00+00  | Scheduled
(2 rows)

 stop_sequence |        name
---------------+--------------------
             1 | Nørreport
             2 | Kongens Nytorv
             3 | Copenhagen Airport
(3 rows)

   id    | scheduled_trips
---------+-----------------
 LINE-5C |               2
 LINE-M2 |               2
 LINE-N1 |               0
(3 rows)
```

`LINE-N1` has no trips. It shows that query 3 keeps routes with zero trips.

## Modelling choice

The `route_stops` key is `(route_id, stop_sequence)`.

- **Assumption:** a route may visit the same stop twice, so the stop can't identify a row, but its position can.
- **Functional dependency:** `(route_id, stop_sequence) → stop_id`.
- **How query 2 uses it:** it lists a route's stops in position order, with exactly one stop per position.

A second stop at the same position is rejected, while the same stop at a new position is accepted:

```bash
docker compose exec -T postgres psql -U mobility -d mobility -c "insert into route_stops values ('LINE-M2', 'STOP-AIRPORT', 2)"
docker compose exec -T postgres psql -U mobility -d mobility -c "insert into route_stops values ('LINE-M2', 'STOP-NORREPORT', 4)"
```

```
ERROR:  duplicate key value violates unique constraint "route_stops_pk"
DETAIL:  Key (route_id, stop_sequence)=(LINE-M2, 2) already exists.
INSERT 0 1
```
