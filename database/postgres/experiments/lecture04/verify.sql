select t.id, t.product_code, t.product_id
from tickets t
left join products p on p.id = t.product_id
where t.product_id is null
   or p.id is null
   or t.product_code is distinct from p.code;

select table_name
from information_schema.view_column_usage
where column_name = 'product_code';

select proname
from pg_proc
where prosrc like '%product_code%';
