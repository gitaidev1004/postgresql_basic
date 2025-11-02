@echo off
REM PostgreSQL 명령 실행 및 로그 저장
set PGPASSWORD=1234
set LOGFILE=C:\pg_logs\psql_output_%date:~0,10%.log
psql -U postgres -d postgres -c "SELECT NOW();" > %LOGFILE%
echo 로그 저장 완료: %LOGFILE%
pause
