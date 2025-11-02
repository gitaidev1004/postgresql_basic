@echo off
REM 데이터베이스 생성 및 삭제 예제
set PGPASSWORD=1234
createdb -U postgres -h localhost sampledb
psql -U postgres -d postgres -c "\l"
dropdb -U postgres -h localhost sampledb
pause
