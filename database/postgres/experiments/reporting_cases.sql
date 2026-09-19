-- Run this script after applying all four reporting mechanisms.
-- Start from a clean container when repeating the complete sequence.

set timezone = 'UTC';

create temp view comparison as
select 'query' as approach, sum(p.amount) as amount, count(*) as payments
from payments p
join tickets t on t.id = p.ticket_id
join trips tr on tr.id = t.trip_id
join routes r on r.id = tr.route_id
where p.status = 'Captured'
  and r.operator_id = 'OP-METRO'
  and p.created_utc::date = '2026-04-29'
union all
select 'function', captured_amount, captured_payments
from captured_revenue_for_day('OP-METRO', '2026-04-29')
union all
select 'view', captured_amount, captured_payments
from daily_captured_revenue
where operator_id = 'OP-METRO' and revenue_date = '2026-04-29'
union all
select 'trigger', captured_amount, captured_payments
from daily_revenue_by_operator
where operator_id = 'OP-METRO' and revenue_date = '2026-04-29';

-- Capture the baseline result before changing source data.
select
    'baseline' as case_name,
    r.operator_id,
    p.created_utc::date as revenue_date,
    sum(p.amount) as captured_amount,
    count(*) as captured_payments
from payments p
join tickets t on t.id = p.ticket_id
join trips tr on tr.id = t.trip_id
join routes r on r.id = tr.route_id
where p.status = 'Captured'
group by r.operator_id, p.created_utc::date
order by r.operator_id, p.created_utc::date;

select * from comparison;

-- 1. Captured payment insert. Compare all four approaches.
insert into payments (
    id, user_id, ticket_id, external_payment_reference,
    amount, currency, status, created_utc
) values (
    'PAY-CASE-CAPTURED', 'USER-1', 'TICKET-1', 'gateway-case-captured',
    36, 'DKK', 'Captured', '2026-04-29 10:00:00+00'
);

select * from comparison;

-- 2. Failed payment insert. It should not contribute to captured revenue.
insert into payments (
    id, user_id, ticket_id, external_payment_reference,
    amount, currency, status, created_utc
) values (
    'PAY-CASE-FAILED', 'USER-1', 'TICKET-1', 'gateway-case-failed',
    50, 'DKK', 'Failed', '2026-04-29 10:05:00+00'
);

select * from comparison;

-- 3. Status correction from Failed to Captured.
update payments
set status = 'Captured'
where id = 'PAY-CASE-FAILED';

select * from comparison;

-- 4. Status correction from Captured to Refunded.
update payments
set status = 'Refunded'
where id = 'PAY-CASE-CAPTURED';

select * from comparison;

-- 5. Delete or replace test data.
delete from payments
where id = 'PAY-CASE-FAILED';

select * from comparison;

-- 6. Duplicate delivery of an external payment reference.
insert into payments (
    id, user_id, ticket_id, external_payment_reference,
    amount, currency, status, created_utc
) values (
    'PAY-CASE-DUPLICATE', 'USER-1', 'TICKET-1', 'gateway-capture-0001',
    36, 'DKK', 'Captured', '2026-04-29 10:10:00+00'
);

select * from comparison;

refresh materialized view daily_captured_revenue;

select * from comparison;

delete from daily_revenue_by_operator;

insert into daily_revenue_by_operator (operator_id, revenue_date, captured_amount, captured_payments)
select r.operator_id, p.created_utc::date, sum(p.amount), count(*)
from payments p
join tickets t on t.id = p.ticket_id
join trips tr on tr.id = t.trip_id
join routes r on r.id = tr.route_id
where p.status = 'Captured'
group by r.operator_id, p.created_utc::date;

select * from comparison;
