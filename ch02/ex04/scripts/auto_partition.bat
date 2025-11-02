@echo off
:: ==========================================
:: 자동 파티션 생성 스크립트 (Windows)
:: ==========================================
setlocal

set PGPASSWORD=your_password_here
set DB_NAME=business_db
set DB_USER=postgres

echo.
echo === 자동 파티션 생성 ===
psql -U %DB_USER% -d %DB_NAME% -c "CALL create_monthly_partition();"

if %errorlevel%==0 (
    echo 파티션 생성 성공!
) else (
    echo 파티션 생성 실패!
)

endlocal
pause
