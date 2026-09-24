insert into tickets
    (id, user_id, trip_id, ticket_code, status, product_code,
     valid_from_utc, valid_to_utc, price, currency)
select 'OLD-' || gen_random_uuid(), user_id, trip_id,
       'CODE-' || gen_random_uuid(), status, product_code,
       valid_from_utc, valid_to_utc, price, currency
from tickets
where id = 'TICKET-1';
