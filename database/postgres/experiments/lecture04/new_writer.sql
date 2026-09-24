insert into tickets
    (id, user_id, trip_id, ticket_code, status, product_id, product_code,
     valid_from_utc, valid_to_utc, price, currency)
select 'NEW-' || gen_random_uuid(), 'USER-1', 'TRIP-M2-20260429-1200',
       'CODE-' || gen_random_uuid(), 'Active', id, code,
       '2026-04-29 00:00:00+00', '2026-04-30 00:00:00+00', 65.00, 'DKK'
from products
where id = :'product_id';
