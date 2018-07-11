# MySQL Guide

A progressive MySQL reference and learning guide. Written against real release
versions of MySQL - content is added and updated as MySQL evolves.

Every example runs against the same sample dealership database in `sample-data/`.
Load it once and follow along from any section.

## How to Use This Guide

Start at the beginning if you are new to SQL. Each section builds on the last.
Joins are the turning point - everything before them is setup, everything after
is where SQL gets genuinely powerful.

If you know the basics, jump to whatever section you need. Each file stands on
its own.

## Sections

| File | What it covers | MySQL version |
|---|---|---|
| [01-SELECT.md](01-SELECT.md) | Basic queries, columns, aliases, DISTINCT | 5.5+ |
| [02-WHERE.md](02-WHERE.md) | Filtering rows, operators, NULL, LIKE, IN, BETWEEN | 5.5+ |
| [03-ORDER-BY.md](03-ORDER-BY.md) | Sorting results, multiple columns, NULL handling | 5.5+ |
| [04-GROUP-BY.md](04-GROUP-BY.md) | Aggregates, COUNT/SUM/AVG/MIN/MAX, HAVING | 5.5+ |
| [05-JOINS.md](05-JOINS.md) | INNER, LEFT, RIGHT joins, multiple joins, self joins | 5.5+ |
| [06-SUBQUERIES.md](06-SUBQUERIES.md) | Subqueries in WHERE, FROM, SELECT, correlated | 5.5+ |
| [07-INDEXES.md](07-INDEXES.md) | What indexes are, when to use them, EXPLAIN | 5.5+ |
| [08-VIEWS.md](08-VIEWS.md) → [10-VIEWS.md](10-VIEWS.md) | Creating and using views, when they help | 5.5+ |
| [EXAMPLES.md](EXAMPLES.md) | Real-world queries combining everything | 5.5+ |

## Version History

| File | What it covers |
|---|---|
| [CHANGELOG.md](CHANGELOG.md) | What changed in each MySQL version |
| [VERSION-5.7.md](VERSION-5.7.md) | MySQL 5.7 new features with examples |
| [VERSION-8.0.md](VERSION-8.0.md) | MySQL 8.0 new features with examples |

## Sample Database

A fictional auto dealership. Five tables: `customers`, `vehicles`,
`salespersons`, `sales`, `service_orders`.

```sql
SOURCE sample-data/schema.sql;
SOURCE sample-data/data.sql;
SOURCE sample-data/views.sql;
```

Or from the command line:

```bash
mysql -u root -p < sample-data/schema.sql
mysql -u root -p < sample-data/data.sql
mysql -u root -p < sample-data/views.sql
```

## Requirements

- MySQL 5.5+ for sections 01-10 and EXAMPLES
- MySQL 5.7+ for VERSION-5.7.md content
- MySQL 8.0+ for VERSION-8.0.md, window functions, and CTEs

## License

MIT
