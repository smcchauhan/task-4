-- Run mysql_basic_data.sql first, then this file, then mysql_queries.sql.
-- It splits the sales table into customers, products and orders.
USE sales_db;

DROP TABLE IF EXISTS orders, customers, products;

CREATE TABLE customers (
    customer_id   VARCHAR(20)  PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    segment       VARCHAR(20)
);

-- Some product IDs have more than one name, so each ID and name pair gets its own key.
CREATE TABLE products (
    product_key  INT AUTO_INCREMENT PRIMARY KEY,
    product_id   VARCHAR(30)  NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category     VARCHAR(30),
    sub_category VARCHAR(30),
    UNIQUE (product_id, product_name)
);

-- One row per product line in an order. Address columns stay here
-- because one customer can ship to different places.
CREATE TABLE orders (
    row_id      INT           PRIMARY KEY,
    order_id    VARCHAR(20)   NOT NULL,
    order_date  DATE          NOT NULL,
    ship_date   DATE          NOT NULL,
    ship_mode   VARCHAR(20)   NOT NULL,
    customer_id VARCHAR(20)   NOT NULL,
    product_key INT           NOT NULL,
    city        VARCHAR(60),
    state       VARCHAR(40),
    postal_code VARCHAR(10),
    region      VARCHAR(20),
    sales       DECIMAL(12,4) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    FOREIGN KEY (product_key) REFERENCES products (product_key)
);

INSERT INTO customers (customer_id, customer_name, segment)
SELECT DISTINCT customer_id, customer_name, segment
FROM sales;

INSERT INTO products (product_id, product_name, category, sub_category)
SELECT DISTINCT product_id, product_name, category, sub_category
FROM sales
ORDER BY product_id, product_name;

INSERT INTO orders
SELECT s.row_id, s.order_id, s.order_date, s.ship_date, s.ship_mode, s.customer_id,
       p.product_key, s.city, s.state, s.postal_code, s.region, s.sales
FROM sales s
INNER JOIN products p
        ON p.product_id = s.product_id AND p.product_name = s.product_name;

-- Check: orders should have the same number of rows as sales.
SELECT (SELECT COUNT(*) FROM sales)     AS sales_rows,
       (SELECT COUNT(*) FROM orders)    AS order_rows,
       (SELECT COUNT(*) FROM customers) AS customers,
       (SELECT COUNT(*) FROM products)  AS products;
