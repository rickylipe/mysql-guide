# SELECT

SELECT is the foundation of every query. It tells MySQL what data you want
back. Everything else - WHERE, JOIN, ORDER BY - are modifiers that shape
that request.

## Basic Syntax

```sql
SELECT column1, column2
FROM table_name;
```

The simplest possible query: pick some columns, name the table.

```sql
SELECT first_name, last_name, city
FROM customers;
```

That returns three columns for every row in the customers table.

## Selecting All Columns

```sql
SELECT *
FROM vehicles;
```

The `*` means "give me everything." Useful when exploring data you are
not familiar with. In production code, name your columns explicitly -
`SELECT *` returns columns in whatever order the table defines them,
which can break things when schemas change.

## Aliases

Aliases rename a column in the output. They do not change the actual
column name in the database.

```sql
SELECT
    first_name AS first,
    last_name  AS last,
    city       AS hometown
FROM customers;
```

Useful when column names are long, unclear, or you are building output
for an application that expects specific field names.

You can also alias without the `AS` keyword - MySQL accepts both:

```sql
SELECT first_name first, last_name last
FROM customers;
```

The `AS` version is clearer. Use it.

## DISTINCT

DISTINCT removes duplicate values from the result.

```sql
SELECT DISTINCT state
FROM customers;
```

Returns each state that appears in the customers table, once. Without
DISTINCT you would get one row per customer, most states appearing
many times.

```sql
SELECT DISTINCT make, model
FROM vehicles;
```

DISTINCT applies to the combination of all selected columns. This
returns each unique make/model pair.

## Expressions and Calculations

You are not limited to returning raw column values. You can calculate
new values inline.

```sql
SELECT
    year,
    make,
    model,
    price,
    price * 0.90 AS discounted_price
FROM vehicles;
```

```sql
SELECT
    id,
    labor_cost + parts_cost AS total_cost
FROM service_orders;
```

## Limiting Results

```sql
SELECT *
FROM vehicles
LIMIT 10;
```

Returns the first 10 rows. Useful when a table has thousands of rows
and you just want to see the structure.

```sql
SELECT *
FROM vehicles
LIMIT 10 OFFSET 20;
```

Skips the first 20 rows and returns the next 10. Used for pagination.

## String Concatenation

MySQL uses CONCAT() to combine strings.

```sql
SELECT
    CONCAT(first_name, ' ', last_name) AS full_name,
    city,
    state
FROM customers;
```

## Useful Functions

A few functions that come up constantly in SELECT:

```sql
SELECT
    UPPER(make)        AS make_upper,
    LOWER(model)       AS model_lower,
    LENGTH(color)      AS color_length,
    ROUND(price, 0)    AS rounded_price,
    NOW()              AS queried_at
FROM vehicles
LIMIT 5;
```

---

Next: [WHERE - filtering rows](02-WHERE.md)
