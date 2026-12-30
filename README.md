# Sales Analysis with MySQL

This project uses MySQL 8 to answer questions about 9,799 order lines. It has 15 basic queries on a single table, and 12 queries that use joins, GROUP BY, HAVING, subqueries and CASE on three related tables.

## Files

- `README.md` explains the project and how to run it.
- `data_cleaning.xlsx` is the workbook with the raw and cleaned data.
- `mysql_basic_data.sql` creates the database and the `sales` table, and then inserts the data.
- `mysql_basic_queries.sql` contains the 15 basic queries.
- `mysql_schema.sql` splits the data into the `customers`, `products` and `orders` tables with primary and foreign keys.
- `mysql_queries.sql` contains the 12 join and grouping queries.

## How to run the project

1. Run `mysql_basic_data.sql` in MySQL Workbench.
2. Run `mysql_basic_queries.sql` to see the basic results.
3. Run `mysql_schema.sql` to create the three related tables.
4. Run `mysql_queries.sql` to see the join and grouping results.

## Limitations

The data has no profit column. For this reason, customers are ranked by total sales, and the project looks at low-selling products instead of products sold at a loss.
