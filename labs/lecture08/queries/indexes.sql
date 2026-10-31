drop index if exists lab08.trips_route_idx;

create index if not exists trips_route_departure_scheduled_idx
    on lab08.trips (route_id, scheduled_departure_utc, id)
    where status = 'Scheduled';
