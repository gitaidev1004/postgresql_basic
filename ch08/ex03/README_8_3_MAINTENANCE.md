README_8_3_MAINTENANCE.md
Files included for PostgreSQL maintenance (VACUUM / ANALYZE / REINDEX / CLUSTER):

- vacuum_analyze_examples.sql : SQL snippets demonstrating VACUUM, VACUUM FULL, VACUUM ANALYZE.
- reindex_cluster_examples.sql : SQL snippets for REINDEX INDEX/TABLE/DATABASE and CLUSTER usage.
- maintenance_tasks.ps1     : PowerShell script to run VACUUM ANALYZE and optionally REINDEX/CLUSTER for listed tables; uses Credential Manager or PGPASSWORD env var.
- Notes: Be cautious with VACUUM FULL, REINDEX DATABASE, and CLUSTER because they can lock tables and be long-running; schedule during maintenance windows.
- Customize paths and names in the PowerShell script for your environment before use.
