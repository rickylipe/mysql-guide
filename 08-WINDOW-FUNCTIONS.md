# Window Functions

Window functions perform calculations across a set of rows related to the
current row. Unlike GROUP BY aggregates, they do not collapse rows - every
row in the result keeps its own identity while also getting a calculated
value based on surrounding rows.

The name comes from the "window" of rows each function looks at to do its
calculation.

**Requires MySQL 8.0+**

## Basic Syntax

```sql
function_name() OVER (
    PARTITION BY column   -- optional: divide rows into groups
    ORDER BY column       -- optional: define row order within the window
)
```

## ROW_NUMBER

Assigns a sequential number to each row within a partition.

```sql
-- Number each sale per salesperson, ordered by date
SELECT
    salesperson_id,
    sale_date,
    sale_price,
    ROW_NUMBER() OVER (
        PARTITION BY salesperson_id
        ORDER BY sale_date
    ) AS sale_number
FROM sales
ORDER BY salesperson_id, sale_date;
```

Each salesperson gets their own numbered sequence starting at 1.

```sql
-- Get each salesperson's most recent sale
SELECT *
FROM (
    SELECT
        s.*,
        ROW_NUMBER() OVER (
            PARTITION BY salesperson_id
            ORDER BY sale_date DESC
        ) AS rn
    FROM sales s
) ranked
WHERE rn = 1;
```

## RANK and DENSE_RANK

RANK assigns the same number to tied rows, then skips numbers.
DENSE_RANK assigns the same number to tied rows, but does not skip.

The sample data has three sales with the same price ($24,500.00) sold
by three different salespersons, which creates a real tie to demonstrate
the difference.

```sql
-- Rank individual sales by price - three sales are tied at $24,500
SELECT
    id,
    salesperson_id,
    sale_date,
    sale_price,
    RANK()       OVER (ORDER BY sale_price DESC) AS rank_with_gaps,
    DENSE_RANK() OVER (ORDER BY sale_price DESC) AS rank_no_gaps
FROM sales
ORDER BY sale_price DESC
LIMIT 10;
```

The three $24,500 sales all receive the same rank. After them:
- RANK jumps over the numbers that were "used up" by the tie
- DENSE_RANK continues with the next sequential number

```sql
-- Rank salespersons by total revenue
SELECT
    salesperson_id,
    SUM(sale_price) AS total_revenue,
    RANK()       OVER (ORDER BY SUM(sale_price) DESC) AS rank_with_gaps,
    DENSE_RANK() OVER (ORDER BY SUM(sale_price) DESC) AS rank_no_gaps
FROM sales
GROUP BY salesperson_id;
```

## SUM and AVG as Window Functions

Aggregate functions can be used as window functions to calculate running
totals or rolling averages without collapsing rows.

```sql
-- Running total of sales revenue by date
SELECT
    sale_date,
    sale_price,
    SUM(sale_price) OVER (
        ORDER BY sale_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM sales
ORDER BY sale_date;
```

```sql
-- Each sale compared to the average for that salesperson
SELECT
    salesperson_id,
    sale_date,
    sale_price,
    AVG(sale_price) OVER (
        PARTITION BY salesperson_id
    ) AS salesperson_avg,
    sale_price - AVG(sale_price) OVER (
        PARTITION BY salesperson_id
    ) AS diff_from_avg
FROM sales
ORDER BY salesperson_id, sale_date;
```

## LAG and LEAD

LAG looks back at a previous row. LEAD looks ahead to a future row.
Both return the value of a column from a different row in the partition.

```sql
-- Month-over-month revenue comparison
SELECT
    YEAR(sale_date)   AS year,
    MONTH(sale_date)  AS month,
    SUM(sale_price)   AS revenue,
    LAG(SUM(sale_price)) OVER (
        ORDER BY YEAR(sale_date), MONTH(sale_date)
    ) AS prev_month_revenue,
    SUM(sale_price) - LAG(SUM(sale_price)) OVER (
        ORDER BY YEAR(sale_date), MONTH(sale_date)
    ) AS month_over_month_change
FROM sales
GROUP BY YEAR(sale_date), MONTH(sale_date)
ORDER BY year, month;
```

```sql
-- Each vehicle's price compared to the next-cheapest in the same make
SELECT
    make,
    model,
    year,
    price,
    LEAD(price) OVER (
        PARTITION BY make
        ORDER BY price
    ) AS next_price_up
FROM vehicles
WHERE status = 'available'
ORDER BY make, price;
```

## NTILE

NTILE divides rows into a specified number of roughly equal buckets.

```sql
-- Divide vehicles into 4 price quartiles
SELECT
    year,
    make,
    model,
    price,
    NTILE(4) OVER (ORDER BY price) AS price_quartile
FROM vehicles
ORDER BY price;
```

Rows in bucket 1 are the cheapest 25%, bucket 4 the most expensive 25%.

## FIRST_VALUE and LAST_VALUE

Return the first or last value in a window frame.

```sql
-- Each sale with the salesperson's best (highest) deal
SELECT
    salesperson_id,
    sale_date,
    sale_price,
    MAX(sale_price) OVER (
        PARTITION BY salesperson_id
    ) AS personal_best
FROM sales
ORDER BY salesperson_id, sale_date;
```

---

Next: [CTEs - Common Table Expressions](09-CTES.md)
