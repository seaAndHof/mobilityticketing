# Lecture 5: journey search in MongoDB

## Run

```bash
docker compose up -d --wait mongo
docker compose exec -T mongo mongosh --quiet --file /scripts/lecture05/reset.js
docker compose exec -T mongo mongosh --quiet --file /scripts/lecture05/search.js
docker compose exec -T mongo mongosh --quiet --file /scripts/lecture05/updates.js
docker compose exec -T mongo mongosh --quiet --file /scripts/lecture05/search.js
```

## Document model

One document per city, route, origin, destination and day, with the departures in an array.

```
{ cityId, routeId, fromStopId, toStopId, serviceDate, price, currency,
  departures: [ { tripId, departureUtc, arrivalUtc, availableSeats, status } ] }
```

People search from one stop to another on a given day, so one document is enough to answer a search. Because there is a new document for each day, the array doesn't keep growing.

The downside is duplicated data. `LAB05-T-OK` is in both the Airport document and the Central document, so both have to be updated when the trip changes.

## Query

[`search.js`](../database/mongodb/lecture05/search.js) returns the scheduled departures from 06:00 up to, but not including, 07:00. On the test data that is `LAB05-T-OK` at 06:20, 36.00 DKK, 10 seats.

## Cancelling a trip

[`updates.js`](../database/mongodb/lecture05/updates.js) cancels `LAB05-T-OK` in all documents. It reports `matchedCount: 2, modifiedCount: 2`, and after that the search returns `[]`. If I only updated one of them, the trip would be cancelled for one destination and not the other.
