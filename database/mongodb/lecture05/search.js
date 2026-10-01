const m = db.getSiblingDB("mobility");

function search(cityId, fromStopId, toStopId, start, end) {
  return m.journey_search
    .aggregate([
      { $match: { cityId, fromStopId, toStopId } },
      { $unwind: "$departures" },
      { $match: { "departures.status": "Scheduled", "departures.departureUtc": { $gte: start, $lt: end } } },
      { $sort: { "departures.departureUtc": 1 } },
      {
        $project: {
          _id: 0, cityId: 1, routeId: 1, fromStopId: 1, toStopId: 1, price: 1, currency: 1,
          tripId: "$departures.tripId",
          departureUtc: "$departures.departureUtc",
          arrivalUtc: "$departures.arrivalUtc",
          availableSeats: "$departures.availableSeats",
        },
      },
    ])
    .toArray();
}

const start = ISODate("2026-10-02T06:00:00Z");
const end = ISODate("2026-10-02T07:00:00Z");

printjson(search("CPH", "STOP-NORREPORT", "STOP-AIRPORT", start, end));
