-- Run mysql_basic_data.sql and then mysql_schema.sql before this file.
USE sales_db;
-- My 12 practice queries (MySQL 8): joins, GROUP BY, HAVING, subqueries and CASE

-- Q1. How much did we sell each month?
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, ROUND(SUM(sales), 2) AS revenue
FROM orders
GROUP BY month
ORDER BY month;
-- Note: I kept just the year and month from the date, then added up sales for each one.

-- Q2. Who are our top 5 customers?
SELECT c.customer_name, ROUND(SUM(o.sales), 2) AS total_sales
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_sales DESC
LIMIT 5;
-- Note: There's no profit column in the data, so I went by total sales.

-- Q3. Which sub-categories sell the most?
SELECT p.category, p.sub_category, ROUND(SUM(o.sales), 2) AS total_sales
FROM orders o
INNER JOIN products p ON p.product_key = o.product_key
GROUP BY p.category, p.sub_category
ORDER BY p.category, total_sales DESC;
-- Note: The category names are in the products table, so I had to join it.

-- Q4. Who orders from us again and again?
SELECT c.customer_name, COUNT(DISTINCT o.order_id) AS order_count
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT o.order_id) > 12
ORDER BY order_count DESC, c.customer_name;
-- Note: I used HAVING because WHERE can't filter on a count.

-- Q5. Which products barely sell?
SELECT p.product_name, ROUND(SUM(o.sales), 2) AS total_sales
FROM products p
INNER JOIN orders o ON o.product_key = p.product_key
GROUP BY p.product_key, p.product_name
HAVING SUM(o.sales) < 10
ORDER BY total_sales;
-- Note: Under 10 in total sales. That doesn't mean a loss, only low sales.

-- Q6. Who didn't order anything in 2018?
SELECT c.customer_id, c.customer_name, c.segment
FROM customers c
LEFT JOIN orders o
       ON o.customer_id = c.customer_id
      AND o.order_date BETWEEN '2018-01-01' AND '2018-12-31'
WHERE o.row_id IS NULL
ORDER BY c.customer_name;
-- Note: I put the date check inside ON. If it goes in WHERE, these customers disappear.

-- Q7. Which products didn't sell in 2018?
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN orders o
       ON o.product_key = p.product_key
      AND o.order_date BETWEEN '2018-01-01' AND '2018-12-31'
WHERE o.row_id IS NULL
ORDER BY p.product_name;
-- Note: LEFT JOIN keeps all products. NULL means nothing matched.

-- Q8. Which sales are bigger than average?
SELECT order_id, sales
FROM orders
WHERE sales > (SELECT AVG(sales) FROM orders)
ORDER BY sales DESC;
-- Note: The small query inside works out the average first.

-- Q9. Who has bought a copier?
SELECT customer_name, segment
FROM customers
WHERE customer_id IN (
    SELECT o.customer_id
    FROM orders o
    INNER JOIN products p ON p.product_key = o.product_key
    WHERE p.sub_category = 'Copiers'
)
ORDER BY customer_name;
-- Note: The inside query finds the buyers and the outside one shows their names.

-- Q10. What's the top seller in each category?
WITH t AS (
    SELECT p.category, p.product_name, SUM(o.sales) AS total_sales
    FROM orders o
    INNER JOIN products p ON p.product_key = o.product_key
    GROUP BY p.product_key, p.category, p.product_name
)
SELECT category, product_name, ROUND(total_sales, 2) AS total_sales
FROM t
WHERE total_sales = (SELECT MAX(x.total_sales) FROM t x WHERE x.category = t.category)
ORDER BY category;
-- Note: I used WITH so I didn't have to write the totals query twice.

-- Q11. Which customers are High, Medium or Low?
SELECT c.customer_name, ROUND(COALESCE(SUM(o.sales), 0), 2) AS total_sales,
       CASE WHEN SUM(o.sales) >= 10000 THEN 'High'
            WHEN SUM(o.sales) >= 3000 THEN 'Medium'
            ELSE 'Low' END AS value_group
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_sales DESC;
-- Note: 10,000 and 3,000 are limits I chose myself.

-- Q12. How often is each ship mode late?
SELECT ship_mode,
       COUNT(*) AS total_lines,
       SUM(CASE WHEN DATEDIFF(ship_date, order_date) >
                CASE ship_mode WHEN 'Same Day' THEN 0
                               WHEN 'First Class' THEN 2
                               WHEN 'Second Class' THEN 3
                               ELSE 5 END
           THEN 1 ELSE 0 END) AS late_lines,
       ROUND(100 * AVG(CASE WHEN DATEDIFF(ship_date, order_date) >
                CASE ship_mode WHEN 'Same Day' THEN 0
                               WHEN 'First Class' THEN 2
                               WHEN 'Second Class' THEN 3
                               ELSE 5 END
           THEN 1 ELSE 0 END), 1) AS late_pct
FROM orders
GROUP BY ship_mode
ORDER BY late_pct DESC;
-- Note: Late means it took longer than the 0, 2, 3 or 5 target days assumed in the workbook.
