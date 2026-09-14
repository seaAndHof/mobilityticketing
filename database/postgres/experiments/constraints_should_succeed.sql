begin;

-- 1. Zero capacity with nothing reserved.
update trips set capacity = 0 where id = 'TRIP-M2-20260429-1200';

-- 2. Every seat reserved.
update trips set reserved_seats = capacity where id = 'TRIP-M2-20260429-0800';

-- 3, 4, 5. Known trip, valid window, new ticket code.
insert into tickets (
    id, user_id, trip_id, ticket_code, status,
    product_code, valid_from_utc, valid_to_utc, price, currency
) values (
    'T-VALID', 'USER-1', 'TRIP-M2-20260429-0800', 'CODE-VALID', 'Active',
    'SINGLE', '2026-04-29 08:00:00+00', '2026-04-29 09:00:00+00', 36, 'DKK'
);

-- 6. Known ticket status.
update tickets set status = 'Cancelled' where id = 'TICKET-1';

-- 7. Free product.
update products set price = 0 where code = 'SINGLE';

-- 8, 9. Payment for an existing ticket, new gateway reference.
insert into payments (
    id, user_id, ticket_id, external_payment_reference,
    amount, currency, status
) values (
    'PAYMENT-VALID', 'USER-1', 'TICKET-1', 'gateway-capture-0003',
    36, 'DKK', 'Captured'
);

-- 10. Ticket id with its own code.
insert into validations (
    id, ticket_id, ticket_code, vehicle_id, stop_id, device_id, result
) values (
    'VALIDATION-VALID', 'TICKET-1', 'CODE-M2-0001',
    'METRO-M2-01', 'STOP-NORREPORT', 'DEVICE-02', 'Accepted'
);

-- 11. Upper-case currency.
update tickets set currency = 'EUR' where id = 'TICKET-1';

rollback;
