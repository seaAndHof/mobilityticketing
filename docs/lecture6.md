# Lecture 6: caching journey search with Redis

The code is in [`Program.cs`](../database/redis/lecture06/CacheLab/Program.cs). It checks Redis first, and if nothing is there it asks MongoDB and saves the result for 20 seconds. All five search inputs are part of the key.

## Run

Needs the .NET 8 SDK. Each run does one search: Nørreport to Airport, 2 October, 06:00 to 07:00.

```bash
docker compose up -d --wait mongo redis
docker compose exec -T mongo mongosh --quiet --file /scripts/lecture05/reset.js
dotnet run --project database/redis/lecture06/CacheLab
```

Delete the cached answer with `docker compose exec -T redis redis-cli DEL '<key printed by the run>'`.

## Results

| Step | Output | Trips | MongoDB calls |
| --- | --- | --- | --- |
| First run | `miss` | `LAB05-T-OK` | 1 |
| Run again | `hit` | `LAB05-T-OK` | 0 |
| Run after more than 20 seconds | `miss` | `LAB05-T-OK` | 1 |

## When the source data changes

| Step | Output | Trips |
| --- | --- | --- |
| Run, then cancel the trip with `updates.js` | `miss` | `LAB05-T-OK` |
| Run within 20 seconds | `hit` | `LAB05-T-OK`, although it is cancelled |
| Delete the key and run | `miss` | none |

So passengers can see a cancelled departure until the key expires or I delete it. Deleting it is not completely safe either, because a search that is already running can save the old result again.

## When Redis or MongoDB is down

With Redis stopped, the program prints `cache unavailable` and `cache write failed`, and still gets the result from MongoDB. With both stopped, it fails with a `TimeoutException` after about 2 seconds.

## Freshness and failures

I went with 20 seconds. A longer expiry would mean fewer calls to MongoDB, but old data would be shown for longer.

Redis is only there to make things faster, so the search should work without it. If MongoDB is down too, I let the search fail, since an empty list would look like there are no departures. I set `BacklogPolicy.FailFast` so the Redis client doesn't sit and wait when the server is down.
