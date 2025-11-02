@echo off
:: ==========================================
:: 월별 파티션 직접 생성 (Windows)
:: ==========================================
setlocal

set PGPASSWORD=your_password_here
set DB_NAME=business_db
set DB_USER=postgres
set TARGET_YEAR=2025
set TARGET_MONTH=11

set PARTITION_NAME=orders_%TARGET_YEAR%%TARGET_MONTH%
set START_DATE=%TARGET_YEAR%-%TARGET_MONTH%-01
set /a NEXT_MONTH=%TARGET_MONTH%+1
if %NEXT_MONTH% GTR 12 (
    set /a NEXT_MONTH=1
    set /a TARGET_YEAR=%TARGET_YEAR%+1
)
set END_DATE=%TARGET_YEAR%-%NEXT_MONTH%-01

echo.
echo === 파티션 생성: %PARTITION_NAME% ===
psql -U %DB_USER% -d %DB_NAME% -c ^
"CREATE TABLE IF NOT EXISTS %PARTITION_NAME%
PARTITION OF orders
FOR VALUES FROM ('%START_DATE%') TO ('%END_DATE%');"

if %errorlevel%==0 (
    echo 파티션 생성 완료: %PARTITION_NAME%
) else (
    echo 파티션 생성 실패!
)

endlocal
pause
