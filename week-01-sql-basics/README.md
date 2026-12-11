# Week 1 · SQL basics: SELECT and WHERE

Part of the DevJoint Data Analytics program. Ten business questions answered with SQL on the Northwind sample database.

**Stack:** MySQL 8.4 · MySQL Workbench · Northwind ([MySQL port](https://github.com/thevedprakash/MySQL-NorthWind-DataBase), snake_case column names)  
**Solutions:** [`DevJoint_week1.sql`](DevJoint_week1.sql). Each query is labeled with its task number.

## Tasks

| # | Business question | Techniques |
|---|---|---|
| 1 | Outreach list of owners and managers, sorted by country and company | `LIKE`, `OR`, column aliases, multi-column `ORDER BY` |
| 2 | Premium products (over $30) that are actually in stock, plus a count | `AND`, `ORDER BY ... DESC`, `COUNT` |
| 3 | Confirm no product has a zero, negative or missing price | `IS NULL`, conditional `SUM`, `MIN` |
| 4 | Orders placed in 2013 that have not shipped yet, oldest first | `IS NULL`, date range, `GROUP BY YEAR()` |
| 5 | Customers missing Region **or** PostalCode, then **both** | `IS NULL` and empty strings, `OR` vs `AND` with parentheses |
| 6 | "Decision-makers only" contact list | pattern matching |
| 7 | Restock list, largest shortage first | calculated column, sort by alias |
| 8 | Age at hire: who joined unusually young or late? | `TIMESTAMPDIFF`, window function `AVG() OVER ()` |
| 9 | Discontinued products still in stock or on order | conditional aggregation |
| 10 | Is .99 / .95 pricing common, or are prices round? | `CASE`, `GROUP BY`, modulo on cents |

## Notes on approach

- **Dates:** Task 4 filters with a date range (`>= '2013-01-01' AND < '2014-01-01'`) instead of `YEAR(order_date) = 2013`, so an index on `order_date` can be used. This copy of Northwind only has orders from 1996–1998, so the 2013 query returns no rows; query 4b shows the orders per year to explain that.
- **NULLs:** missing values are tested with `IS NULL`, since `= NULL` never matches. Task 5 also treats empty strings (`''`) as missing.
- **Age at hire:** `TIMESTAMPDIFF(YEAR, birth_date, hire_date)` counts full years. The team average is shown next to each employee with `AVG() OVER ()`, which keeps every row instead of collapsing them.
- **Price endings:** the cents of a price are taken as `ROUND(unit_price * 100) % 100`, so 19.99 gives 99 and 18.00 gives 0.

## How to run

1. Install MySQL Community Server 8.4 and connect to it in MySQL Workbench.
2. Download `northwind_ddl.sql` and `northwind_data.sql` from the [MySQL port of Northwind](https://github.com/thevedprakash/MySQL-NorthWind-DataBase).
3. Run `northwind_ddl.sql` first (it creates the `NorthWind` schema and tables), then `northwind_data.sql` with `USE NorthWind;` added at the top (it loads the rows).
4. Open `DevJoint_week1.sql` and run the queries one at a time.
