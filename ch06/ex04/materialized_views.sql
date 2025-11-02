-- materialized_views.sql
-- 6.4: materialized view 생성 및 갱신 예제

DROP MATERIALIZED VIEW IF EXISTS mv_training_data;
CREATE MATERIALIZED VIEW mv_training_data AS
SELECT c.id AS customer_id,
       COALESCE(ua.total_purchase,0) AS total_purchase,
       COALESCE(ura.purchase_7d,0) AS purchase_7d,
       COALESCE(ura.purchase_30d,0) AS purchase_30d,
       COALESCE(ua.avg_purchase,0) AS avg_purchase,
       COALESCE(ua.purchase_count,0) AS purchase_count,
       COALESCE(ua.last_order, now() - interval '10 year') AS last_order
FROM customers c
LEFT JOIN user_aggregates ua ON c.id = ua.customer_id
LEFT JOIN user_rolling_agg ura ON c.id = ura.customer_id;

-- unique index needed for CONCURRENTLY refresh
CREATE UNIQUE INDEX IF NOT EXISTS mv_training_data_cust_idx ON mv_training_data(customer_id);
