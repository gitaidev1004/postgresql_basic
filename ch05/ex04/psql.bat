:: 단일 DB 복원
pg_restore -U postgres -d mydb -v "C:\pg_backup\logical\mydb.backup"

:: 전체 DB 복원
psql -U postgres -f "C:\pg_backup\logical\all_dbs.sql"
