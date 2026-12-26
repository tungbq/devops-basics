# More MySQL hands-on

Joins, grouping, window functions, indexes and transactions on a small shop database. Run the blocks in order.

## Start MySQL

```bash
docker run --name demo-mysql -e MYSQL_ROOT_PASSWORD=my-secret-pw -d mysql:8.4
docker exec -it demo-mysql mysql -uroot -pmy-secret-pw
```

MySQL needs a few seconds to start. If the second command cannot connect, run it again.

## 1. Sample data

```sql
CREATE DATABASE shop;
USE shop;

CREATE TABLE customers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  city VARCHAR(50) NOT NULL
);

CREATE TABLE orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  created_at DATE NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(id)
);

INSERT INTO customers (name, city) VALUES
  ('An', 'Hanoi'), ('Binh', 'Da Nang'), ('Chi', 'Hanoi'), ('Dung', 'Hue');

INSERT INTO orders (customer_id, amount, created_at) VALUES
  (1, 120.00, '2026-01-05'), (1, 80.00, '2026-02-11'), (2, 200.00, '2026-01-20'),
  (3, 50.00, '2026-03-02'), (1, 310.00, '2026-03-15'), (2, 40.00, '2026-03-18');
```

## 2. Joins

`JOIN` keeps customers that have orders. `LEFT JOIN` keeps every customer.

```sql
SELECT c.name, o.amount
FROM customers c
JOIN orders o ON o.customer_id = c.id
ORDER BY o.amount DESC;

-- customers who never ordered
SELECT c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL;
```

## 3. Grouping

`WHERE` filters rows before grouping, `HAVING` filters the groups.

```sql
SELECT c.city, COUNT(*) AS orders, SUM(o.amount) AS total
FROM orders o
JOIN customers c ON c.id = o.customer_id
WHERE o.created_at >= '2026-01-01'
GROUP BY c.city
HAVING total > 100
ORDER BY total DESC;
```

## 4. Window functions and CTEs

A window function calculates over related rows without collapsing them into one.

```sql
-- running total per customer
SELECT customer_id, created_at, amount,
       SUM(amount) OVER (PARTITION BY customer_id ORDER BY created_at) AS running_total
FROM orders
ORDER BY customer_id, created_at;

-- each customer's largest order, using a CTE
WITH ranked AS (
  SELECT customer_id, amount,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY amount DESC) AS position
  FROM orders
)
SELECT c.name, r.amount
FROM ranked r
JOIN customers c ON c.id = r.customer_id
WHERE r.position = 1;
```

## 5. Indexes and EXPLAIN

`EXPLAIN` shows how MySQL will run a query. Compare the `type` and `key` columns before and after adding an index.

```sql
EXPLAIN SELECT * FROM orders WHERE created_at = '2026-03-02';

CREATE INDEX idx_orders_created_at ON orders (created_at);

EXPLAIN SELECT * FROM orders WHERE created_at = '2026-03-02';
```

The first plan reads the whole table (`type: ALL`), the second uses the index (`type: ref`).

## 6. Transactions

Changes inside a transaction happen together or not at all.

```sql
START TRANSACTION;
UPDATE orders SET amount = 0 WHERE customer_id = 1;
SELECT SUM(amount) FROM orders;
ROLLBACK;

SELECT SUM(amount) FROM orders;  -- back to 800.00
```

## Try next

- Find the month with the highest revenue using `DATE_FORMAT`.
- Create a view for "total per customer" and query it.
- Add a user that can only read the `shop` database.

## Clean up

```bash
docker rm -f demo-mysql
```

## Reference

- [Window functions](https://dev.mysql.com/doc/refman/8.4/en/window-functions.html)
- [EXPLAIN output](https://dev.mysql.com/doc/refman/8.4/en/explain-output.html)
- [Transactions](https://dev.mysql.com/doc/refman/8.4/en/commit.html)
