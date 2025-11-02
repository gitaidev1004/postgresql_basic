-- vacuum_analyze_examples.sql
-- Examples for VACUUM and ANALYZE usage in PostgreSQL.
-- Usage: psql -U postgres -d mydb -f vacuum_analyze_examples.sql

-- 1) Basic VACUUM (no lock, marks tuples reusable)
VACUUM VERBOSE users;

-- 2) VACUUM FULL (reclaims space, exclusive lock; run during maintenance window)
-- WARNING: VACUUM FULL acquires an exclusive lock on the table.
VACUUM FULL VERBOSE users;

-- 3) VACUUM ANALYZE (vacuum + analyze statistics update)
VACUUM (VERBOSE, ANALYZE) users;

-- 4) Analyze specific table or entire DB
ANALYZE VERBOSE orders;
ANALYZE VERBOSE; -- analyze all tables
