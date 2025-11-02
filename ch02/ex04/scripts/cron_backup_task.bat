@echo off
:: ==========================================
:: PostgreSQL 자동 백업 스케줄 (Windows)
:: ==========================================
:: 이 스크립트는 작업 스케줄러(Task Scheduler)에 등록하여
:: 매일 또는 주기적으로 실행하도록 설정할 수 있습니다.
:: ==========================================

setlocal
set SCRIPT_DIR=%~dp0
set LOG_FILE=%SCRIPT_DIR%\backup_log.txt

echo [%date% %time%] === 백업 시작 === >> "%LOG_FILE%"
call "%SCRIPT_DIR%\backup_restore.bat" >> "%LOG_FILE%" 2>&1
echo [%date% %time%] === 백업 종료 === >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

endlocal
