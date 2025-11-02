@echo off
REM PostgreSQL psql 접속 테스트
set PGPASSWORD=1234
psql -U postgres -h localhost -d postgres -c "\l"
pause
