-- pg_cron_schedule.sql
-- Example pg_cron jobs to schedule incremental aggregation and materialized view refresh
-- Requires pg_cron extension installed and running
-- Run as superuser or a role with privileges to schedule

-- Enable extension (may need superuser)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- schedule incremental aggregation every 5 minutes
SELECT cron.schedule('agg_incremental_5min', '*/5 * * * *', $$SELECT refresh_user_aggregates_incremental();$$);

-- schedule full refresh daily at 03:00
SELECT cron.schedule('agg_full_daily', '0 3 * * *', $$SELECT refresh_user_aggregates_full();$$);

-- schedule materialized view refresh nightly at 03:30
SELECT cron.schedule('refresh_mv', '30 3 * * *', $$REFRESH MATERIALIZED VIEW CONCURRENTLY mv_training_data;$$);
