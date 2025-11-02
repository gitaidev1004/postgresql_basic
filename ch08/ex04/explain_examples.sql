-- explain_examples.sql
-- Sample schema and queries for EXPLAIN / EXPLAIN ANALYZE exercises.
-- Usage: psql -U postgres -d mydb -f explain_examples.sql

-- 1) Create sample tables and populate with synthetic data
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS orders;
CREATE TABLE customers (
  id SERIAL PRIMARY KEY,
  name TEXT,
  region TEXT
);

CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(id),
  amount NUMERIC,
  order_date TIMESTAMP DEFAULT NOW()
);

-- Insert sample customers
INSERT INTO customers (name, region)
SELECT 'cust_' || g, (ARRAY['KR','US','EU','AP'])[ (random()*3+1)::int ]
FROM generate_series(1,1000) g;

-- Insert a larger number of orders to create realistic distribution
INSERT INTO orders (customer_id, amount, order_date)
SELECT (random()*999 + 1)::int, (random()*1000)::numeric, NOW() - (random()*365)::int * INTERVAL '1 day'
FROM generate_series(1,200000);

-- 2) Create an index on customer_id and order_date for performance tests
CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_order_date ON orders(order_date);

-- 3) Example queries to analyze
-- A: Simple selective query (should use index)
EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT * FROM orders WHERE customer_id = 10;

-- B: Aggregation with GROUP BY (may require sequential scan depending on selectivity)
EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT customer_id, count(*) AS cnt, sum(amount) AS total
FROM orders WHERE order_date > now() - INTERVAL '90 days'
GROUP BY customer_id
ORDER BY total DESC LIMIT 10;

-- C: Join that could benefit from work_mem tuning
EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)
SELECT c.region, sum(o.amount) AS revenue
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date > now() - INTERVAL '180 days'
GROUP BY c.region;

-- 4) work_mem experiment: run with different work_mem values
-- Example usage in psql:
-- SET LOCAL work_mem = '16MB'; EXPLAIN (ANALYZE, BUFFERS) SELECT ...;
-- SET LOCAL work_mem = '128MB'; EXPLAIN (ANALYZE, BUFFERS) SELECT ...;
