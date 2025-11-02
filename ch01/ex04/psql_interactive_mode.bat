@echo off
REM PostgreSQL 대화형 접속
set PGPASSWORD=1234
psql -U postgres -h localhost -p 5432 -d postgres
pause
