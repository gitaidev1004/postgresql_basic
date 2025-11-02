@echo off
REM PostgreSQL 단일 SQL 명령 실행 예제
set PGPASSWORD=1234
psql -U postgres -h localhost -p 5432 -c "SELECT version();"
pause
