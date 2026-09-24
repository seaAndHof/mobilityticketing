# Lecture 4: migration stages and verification

Run every SQL file with:

```bash
docker compose exec -T postgres psql -U mobility -d mobility < <file>
```

The compatibility check runs the old and new readers and writers:

```bash
for f in old_reader new_reader old_writer new_writer; do
  echo "== $f"
  docker compose exec -T postgres psql -U mobility -d mobility -v product_id=$DAY_ID < database/postgres/experiments/lecture04/$f.sql
done
```

## 1. Existing tickets

```bash
docker compose down -v
docker compose up -d --wait
```

Run migrations 011, 020, 021 and 022, then `baseline.sql`:

```
    id    | product_code | price | currency
----------+--------------+-------+----------
 TICKET-1 | SINGLE       | 36.00 | DKK
 TICKET-2 | SINGLE       | 36.00 | DKK
 TICKET-3 | DAY          | 65.00 | DKK
```

Run the compatibility check. The old reader and writer work. The new ones fail, because `product_id` doesn't exist yet.

## 2. Compatible overlap

Run `030_expand_product_identity.sql`. Products get an id, and tickets get an empty `product_id` next to `product_code`. Pick DAY's id for the new writer, then run the compatibility check:

```bash
DAY_ID=$(docker compose exec -T postgres psql -U mobility -d mobility -Atc "select id from products where code = 'DAY'")
```

All four scripts work. The new reader finds each product through `product_code` while `product_id` is still empty.

## 3. Backfill

Run `031_backfill_ticket_product.sql` twice:

```
UPDATE 5
UPDATE 0
```

## 4. A late old writer

`old_writer.sql` adds a ticket without a `product_id` (`INSERT 0 1`). Running the backfill again fills it in (`UPDATE 1`).

## 5. Checks before removing product_code

`verify.sql` returns 0 rows for each of its three checks: tickets with a missing or wrong `product_id`, views that use `product_code`, and functions that use `product_code`. Then `032_require_ticket_product.sql` makes `product_id` required.

## 6. Prices and currencies are unchanged

`new_reader.sql` now finds each product through `product_id`. The original tickets have the same product, price and currency as in step 1:

```
                    id                    |         resolved_product_id          | resolved_code | price | currency
------------------------------------------+--------------------------------------+---------------+-------+----------
 TICKET-1                                 | 7b08daab-9ca1-4ca6-a883-0a3fdd6f0fec | SINGLE        | 36.00 | DKK
 TICKET-2                                 | 7b08daab-9ca1-4ca6-a883-0a3fdd6f0fec | SINGLE        | 36.00 | DKK
 TICKET-3                                 | f6e0ab18-6374-455d-8c29-a61dc4a7eaae | DAY           | 65.00 | DKK
```

## Compatibility

| Script | Before 030 | After 030 | After 032 |
| --- | --- | --- | --- |
| Old reader | Works | Works | Works |
| Old writer | Works | Works | Fails |
| New reader | Fails | Works | Works |
| New writer | Fails | Works | Works |

After 032 the old writer fails, so old writers must be stopped before 032:

```
ERROR:  null value in column "product_id" of relation "tickets" violates not-null constraint
```
