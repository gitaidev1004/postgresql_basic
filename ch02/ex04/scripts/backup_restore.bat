@echo off
:: ==========================================
:: PostgreSQL Backup & Restore Script (Windows)
:: ==========================================
:: 작성자: 건양
:: 버전: 1.0
:: 환경: PostgreSQL 18.x / Windows
:: ==========================================

setlocal
set DB_NAME=business_db
set DB_USER=postgres
set BACKUP_DIR=C:\db_backups
set PGPASSWORD=your_password_here

if not exist "%BACKUP_DIR%" (
    mkdir "%BACKUP_DIR%"
)

set TIMESTAMP=%date:~-4%%date:~4,2%%date:~7,2%_%time:~0,2%%time:~3,2%
set FILE_NAME=%BACKUP_DIR%\%DB_NAME%_%TIMESTAMP%.backup

echo.
echo === PostgreSQL 백업 시작: %DB_NAME% ===
pg_dump -U %DB_USER% -F c -b -v -f "%FILE_NAME%" %DB_NAME%

if %errorlevel%==0 (
    echo 백업 완료: "%FILE_NAME%"
) else (
    echo 백업 실패!
)

echo.
echo === 복원 예시 명령 ===
echo pg_restore -U %DB_USER% -d %DB_NAME% -v "%FILE_NAME%"
echo ==========================================

endlocal
pause
