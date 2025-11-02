# tuning_workflow.md
This file describes a practical workflow for EXPLAIN/ANALYZE driven tuning.

1. Reproduce the slow query in a test database. Use the same dataset sizes if possible.
2. Run ANALYZE on involved tables:
   psql -U postgres -d mydb -c "ANALYZE VERBOSE orders; ANALYZE VERBOSE customers;"
3. Run EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) on the query and save output.
4. Compare estimate vs actual. If estimates are way off:
   - Run VACUUM ANALYZE on the table.
   - Check for missing statistics on columns used in WHERE/JOIN predicates.
5. Check join type (Nested Loop / Hash / Merge). If Hash Join spilled to disk:
   - Increase work_mem for the session: SET LOCAL work_mem = '64MB';
   - Re-run EXPLAIN ANALYZE and compare.
6. If sequential scans dominate a selective predicate, add appropriate index:
   CREATE INDEX ON orders (customer_id) ;
   Then ANALYZE and re-test.
7. For aggregation-heavy queries consider materialized views:
   CREATE MATERIALIZED VIEW mv_recent_revenue AS SELECT ...;
   REFRESH MATERIALIZED VIEW CONCURRENTLY mv_recent_revenue;
8. Use pg_stat_statements to find candidates for tuning:
   SELECT query, calls, total_time, mean_time FROM pg_stat_statements ORDER BY total_time DESC LIMIT 20;
9. Automate slow-plan logging using auto_explain (postgresql.conf settings in auto_explain.conf.snippet).
10. Document before/after EXPLAIN outputs and keep them for regression checks.
