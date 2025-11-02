-- reindex_cluster_examples.sql
-- Examples for REINDEX and CLUSTER operations. Run as superuser when needed.
-- Usage: psql -U postgres -d mydb -f reindex_cluster_examples.sql

-- 1) Reindex a specific index
REINDEX INDEX IF EXISTS idx_orders_customer;

-- 2) Reindex a table (all its indexes)
REINDEX TABLE IF EXISTS users;

-- 3) Reindex an entire database (long running)
-- REINDEX DATABASE mydb;

-- 4) Create an index to be used for CLUSTER and then cluster the table
CREATE INDEX IF NOT EXISTS idx_users_name ON users (name);
-- Perform CLUSTER using the index (locks the table during operation)
CLUSTER users USING idx_users_name;

-- 5) To persist clustering for future CLUSTER (optional)
-- ALTER TABLE users SET (fillfactor = 70); -- tune for performance
-- Note: PostgreSQL does not maintain physical order automatically; CLUSTER must be run periodically.
