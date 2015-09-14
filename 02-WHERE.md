# WHERE

WHERE filters which rows come back. Without it, SELECT returns every row
in the table. With it, you get only the rows that match your condition.

## Basic Syntax

```sql
SELECT column1, column2
FROM table_name
WHERE condition;
```

## Comparison Operators

```sql
-- Equal
SELECT * FROM vehicles WHERE make = 'Toyota';

-- Not equal
SELECT * FROM vehicles WHERE status != 'sold';

-- Greater than / less than
SELECT * FROM vehicles WHERE price > 30000;
SELECT * FROM vehicles WHERE mileage < 10000;

-- Greater than or equal / less than or equal
SELECT * FROM vehicles WHERE year >= 2018;
SELECT * FROM vehicles WHERE price <= 25000;
```

## AND and OR

Combine multiple conditions with AND and OR.

```sql
-- Both conditions must be true
SELECT * FROM vehicles
WHERE make = 'Toyota'
AND year >= 2018;

-- Either condition can be true
SELECT * FROM vehicles
WHERE make = 'Toyota'
OR make = 'Honda';
```

When mixing AND and OR, use parentheses to make the logic explicit.
MySQL evaluates AND before OR, which can produce unexpected results
without them.

```sql
-- Without parentheses - might not do what you expect
SELECT * FROM vehicles
WHERE make = 'Toyota' OR make = 'Honda'
AND year >= 2018;

-- With parentheses - clear intent
SELECT * FROM vehicles
WHERE (make = 'Toyota' OR make = 'Honda')
AND year >= 2018;
```

## IN

IN checks whether a value matches any value in a list. Cleaner than
chaining multiple OR conditions.

```sql
-- Without IN
SELECT * FROM vehicles
WHERE make = 'Toyota'
OR make = 'Honda'
OR make = 'Nissan';

-- With IN - same result, easier to read
SELECT * FROM vehicles
WHERE make IN ('Toyota', 'Honda', 'Nissan');
```

NOT IN excludes matching values:

```sql
SELECT * FROM vehicles
WHERE make NOT IN ('Toyota', 'Honda', 'Nissan');
```

## BETWEEN

BETWEEN checks for values within a range, inclusive on both ends.

```sql
SELECT * FROM vehicles
WHERE price BETWEEN 20000 AND 35000;

SELECT * FROM sales
WHERE sale_date BETWEEN '2016-01-01' AND '2016-12-31';
```

## LIKE

LIKE matches patterns in strings. The `%` wildcard matches any sequence
of characters. The `_` wildcard matches exactly one character.

```sql
-- Starts with
SELECT * FROM customers WHERE last_name LIKE 'S%';

-- Ends with
SELECT * FROM vehicles WHERE model LIKE '%4';

-- Contains
SELECT * FROM service_orders WHERE description LIKE '%oil change%';

-- Single character wildcard
SELECT * FROM customers WHERE state LIKE 'M_';
```

LIKE is case insensitive by default in MySQL with the default collation.

## NULL

NULL means no value - not zero, not empty string, but the absence of
a value. NULL comparisons require special handling.

This does NOT work:

```sql
-- Wrong - always returns no rows
SELECT * FROM vehicles WHERE trim = NULL;
```

This is correct:

```sql
SELECT * FROM vehicles WHERE trim IS NULL;
SELECT * FROM vehicles WHERE trim IS NOT NULL;
```

NULL behaves unexpectedly in comparisons. Any comparison with NULL
evaluates to NULL (not true, not false), which MySQL treats as false
in a WHERE clause. Always use IS NULL or IS NOT NULL.

## NOT

NOT inverts a condition.

```sql
SELECT * FROM vehicles WHERE NOT status = 'sold';
SELECT * FROM vehicles WHERE status != 'sold'; -- same thing
SELECT * FROM vehicles WHERE make NOT LIKE '%an%';
```

## Practical Examples

```sql
-- Available vehicles under $35,000 from 2018 or newer
SELECT year, make, model, price
FROM vehicles
WHERE status = 'available'
AND year >= 2018
AND price < 35000
ORDER BY price;

-- Customers from Missouri with a gmail address
SELECT first_name, last_name, email
FROM customers
WHERE state = 'MO'
AND email LIKE '%@gmail.com';

-- Service orders with total cost over $500
SELECT id, description, labor_cost + parts_cost AS total
FROM service_orders
WHERE labor_cost + parts_cost > 500;
```

---

Next: [ORDER BY - sorting results](03-ORDER-BY.md)
