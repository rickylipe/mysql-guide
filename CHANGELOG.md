# Changelog

This guide tracks MySQL version releases and documents what changed,
what was added, and which sections were updated accordingly.

---

## MySQL 5.5 (December 2010)

**Baseline version for this guide.**

Key features established at this version:

- InnoDB became the default storage engine
- InnoDB supports foreign keys, transactions, and row-level locking
- Stored procedures, functions, triggers, and views
- INFORMATION_SCHEMA for metadata queries
- Partitioning support

All sections 01 through 10 and the initial EXAMPLES.md are written
against MySQL 5.5 compatibility.

---

## MySQL 5.6 (February 2013)

Notable improvements over 5.5:

- Full-text search now supported on InnoDB tables
- Online DDL - many ALTER TABLE operations no longer lock the full table
- Improved query optimizer
- EXPLAIN now works with INSERT, UPDATE, DELETE, and REPLACE
- Fractional seconds in TIME, DATETIME, and TIMESTAMP columns
- InnoDB performance improvements

No new query syntax requiring a guide section update.

---

## MySQL 5.7 (October 2015)

**Guide updated:** Added [VERSION-5.7.md](VERSION-5.7.md)

Key additions:

- **JSON data type** - native storage and querying of JSON documents
- **Generated columns** - virtual and stored columns computed from expressions
- **JSON functions** - JSON_EXTRACT, JSON_SET, JSON_KEYS, JSON_CONTAINS, etc.
- **`->` and `->>` operators** - shorthand for JSON path extraction
- **sys schema** - diagnostic views built on Performance Schema
- **EXPLAIN FORMAT=JSON** - detailed execution plan output

---

## MySQL 8.0 (April 2018)

**Guide updated:** Added [VERSION-8.0.md](VERSION-8.0.md),
[08-WINDOW-FUNCTIONS.md](08-WINDOW-FUNCTIONS.md),
[09-CTES.md](09-CTES.md), and 8.0 examples to EXAMPLES.md.

Key additions:

- **Window functions** - ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD, NTILE,
  FIRST_VALUE, running totals, and more
- **CTEs** - WITH clause for named temporary result sets, including
  recursive CTEs for hierarchical data
- **Roles** - named privilege collections assignable to users
- **Invisible indexes** - test index removal without dropping
- **Descending indexes** - true DESC index support
- **Default charset** changed from latin1 to utf8mb4
- **Improved JSON** - JSON_PRETTY, JSON_MERGE_PATCH, JSON_OVERLAPS, and more
- **Atomic DDL** - schema changes are now fully transactional
