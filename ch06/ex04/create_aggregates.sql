-- create_aggregates.sql
-- 6.4: SQL 집계 예제 및 요약 테이블 생성
-- 실행: psql -U postgres -d ai_project -f create_aggregates.sql

-- 1) 사용자별 기본 집계 테이블 (total, avg, count)
DROP TABLE IF EXISTS user_aggregates;
CREATE TABLE user_aggregates AS
SELECT customer_id,
       SUM(purchase_amount) AS total_purchase,
       AVG(purchase_amount) AS avg_purchase,
       COUNT(*) AS purchase_count,
       MAX(order_date) AS last_order
FROM orders
GROUP BY customer_id;

CREATE INDEX IF NOT EXISTS idx_user_aggregates_customer ON user_aggregates(customer_id);
CREATE INDEX IF NOT EXISTS idx_user_aggregates_last_order ON user_aggregates(last_order);

-- 2) 기간별 집계(7일/30일)
DROP TABLE IF EXISTS user_rolling_agg;
CREATE TABLE user_rolling_agg AS
SELECT customer_id,
       SUM(purchase_amount) FILTER (WHERE order_date >= now() - interval '7 days') AS purchase_7d,
       SUM(purchase_amount) FILTER (WHERE order_date >= now() - interval '30 days') AS purchase_30d
FROM orders
GROUP BY customer_id;

CREATE INDEX IF NOT EXISTS idx_user_rolling_customer ON user_rolling_agg(customer_id);
