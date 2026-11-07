CREATE OR REPLACE FUNCTION lab09.book(
    p_request_id text,
    p_passenger_id text,
    p_trip_id text
)
RETURNS bigint
LANGUAGE plpgsql
AS $$
DECLARE
    v_id bigint;
BEGIN
    INSERT INTO lab09.bookings (request_id, passenger_id, trip_id)
    VALUES (p_request_id, p_passenger_id, p_trip_id)
    ON CONFLICT (request_id) DO NOTHING
    RETURNING id INTO v_id;

    IF v_id IS NULL THEN
        SELECT id INTO STRICT v_id
        FROM lab09.bookings
        WHERE request_id = p_request_id AND passenger_id = p_passenger_id AND trip_id = p_trip_id;
        RETURN v_id;
    END IF;

    UPDATE lab09.trips
    SET reserved_seats = reserved_seats + 1
    WHERE id = p_trip_id AND status = 'Scheduled' AND reserved_seats < capacity;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Trip % is full or cancelled', p_trip_id;
    END IF;

    RETURN v_id;
END;
$$;
