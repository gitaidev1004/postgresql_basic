@echo off
REM SQL 파일 실행 예제
set PGPASSWORD=1234
psql -U postgres -d postgres -f "C:\scripts\init_table.sql"
pause
