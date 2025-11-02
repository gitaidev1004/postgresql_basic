README_EXPLAIN_ANALYZE.md
Files included:
- explain_examples.sql : sample schema, data population, and EXPLAIN ANALYZE queries.
- setup_pg_stat_statements.sql : install pg_stat_statements extension.
- auto_explain.conf.snippet : snippet to add to postgresql.conf for auto_explain settings.
- tuning_workflow.md : step-by-step tuning workflow using EXPLAIN/ANALYZE

Usage notes:
1. Load explain_examples.sql into a dev/test database to create sample data and run the EXPLAIN examples:
   psql -U postgres -d mydb -f explain_examples.sql
2. Install pg_stat_statements (run as superuser):
   psql -U postgres -d mydb -f setup_pg_stat_statements.sql
3. Add the auto_explain.conf.snippet settings to your postgresql.conf and restart PostgreSQL.
4. Follow tuning_workflow.md for a pragmatic tuning process.
