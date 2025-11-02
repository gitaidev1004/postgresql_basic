-- plpgsql_aggregate_functions.sql
-- 6.4: PL/pgSQL 자동화 함수 예제 (전체 재생성 및 증분 갱신)

-- state table for incremental run
CREATE TABLE IF NOT EXISTS agg_state (
  job_name TEXT PRIMARY KEY,
  last_run TIMESTAMP
);

INSERT INTO agg_state (job_name, last_run)
VALUES ('user_agg_job', now() - interval '1 day')
ON CONFLICT (job_name) DO NOTHING;

-- full refresh function
CREATE OR REPLACE FUNCTION refresh_user_aggregates_full() RETURNS VOID AS $$
BEGIN
  TRUNCATE TABLE user_aggregates;
  INSERT INTO user_aggregates (customer_id, total_purchase, avg_purchase, purchase_count, last_order)
  SELECT customer_id, SUM(purchase_amount), AVG(purchase_amount), COUNT(*), MAX(order_date)
  FROM orders
  GROUP BY customer_id;
END;
$$ LANGUAGE plpgsql;

-- incremental refresh function
CREATE OR REPLACE FUNCTION refresh_user_aggregates_incremental() RETURNS INTEGER AS $$
DECLARE
  last_ts TIMESTAMP;
  moved INT := 0;
BEGIN
  SELECT last_run INTO last_ts FROM agg_state WHERE job_name='user_agg_job';
  IF last_ts IS NULL THEN
    last_ts := now() - interval '1 day';
  END IF;

  WITH delta AS (
    SELECT customer_id, SUM(purchase_amount) AS delta_total, AVG(purchase_amount) AS delta_avg, COUNT(*) AS delta_count, MAX(order_date) AS delta_last
    FROM orders
    WHERE order_date > last_ts
    GROUP BY customer_id
  )
  INSERT INTO user_aggregates (customer_id, total_purchase, avg_purchase, purchase_count, last_order)
  SELECT d.customer_id, d.delta_total, d.delta_avg, d.delta_count, d.delta_last FROM delta d
  ON CONFLICT (customer_id) DO UPDATE
    SET total_purchase = user_aggregates.total_purchase + EXCLUDED.total_purchase,
        purchase_count = user_aggregates.purchase_count + EXCLUDED.purchase_count,
        avg_purchase = (user_aggregates.total_purchase + EXCLUDED.total_purchase) / NULLIF(user_aggregates.purchase_count + EXCLUDED.purchase_count,0),
        last_order = GREATEST(user_aggregates.last_order, EXCLUDED.last_order);

  GET DIAGNOSTICS moved = ROW_COUNT;
  UPDATE agg_state SET last_run = now() WHERE job_name='user_agg_job';
  RETURN moved;
END;
$$ LANGUAGE plpgsql;
