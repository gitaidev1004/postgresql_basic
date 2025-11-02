-- setup_pg_stat_statements.sql
-- Install and configure pg_stat_statements extension; run as superuser.
-- Usage: psql -U postgres -d mydb -f setup_pg_stat_statements.sql
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
-- Query top heavy statements
-- SELECT query, calls, total_time, mean_time, rows FROM pg_stat_statements ORDER BY total_time DESC LIMIT 20;
