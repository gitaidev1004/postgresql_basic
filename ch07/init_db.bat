@echo off
setlocal enabledelayedexpansion

REM === 환경 설정 ===
set PGHOST=db
set PGPORT=5432
set PGUSER=svc_user
set PGPASSWORD=S3cureP@ss
set PGDATABASE=ai_service

echo Waiting for PostgreSQL to be ready...

:waitloop
REM === PostgreSQL 연결 가능 여부 확인 ===
pg_isready -h %PGHOST% -p %PGPORT% >nul 2>&1
if errorlevel 1 (
    echo Waiting for postgres...
    timeout /t 1 >nul
    goto waitloop
)

echo PostgreSQL is ready. Initializing database...

REM === schema.sql 실행 ===
psql "postgresql://%PGUSER%:%PGPASSWORD%@%PGHOST%:%PGPORT%/%PGDATABASE%" -f "C:\app\sql\schema.sql"
if errorlevel 1 (
    echo Failed to execute schema.sql
    exit /b 1
)

REM === plpgsql_functions.sql 실행 ===
psql "postgresql://%PGUSER%:%PGPASSWORD%@%PGHOST%:%PGPORT%/%PGDATABASE%" -f "C:\app\sql\plpgsql_functions.sql"
if errorlevel 1 (
    echo Failed to execute plpgsql_functions.sql
    exit /b 1
)

echo Database initialized successfully.

endlocal
