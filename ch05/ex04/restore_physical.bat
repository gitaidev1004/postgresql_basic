:: ======================================================
:: 물리적 백업 복원 절차
:: ======================================================
:: 1. PostgreSQL 서비스 중지
net stop postgresql-x64-18

:: 2. 기존 데이터 디렉터리 백업/삭제
::    (예: C:\Program Files\PostgreSQL\18\data_old)
ren "C:\Program Files\PostgreSQL\18\data" data_old

:: 3. 백업 디렉터리 복사
xcopy /E /I /H "C:\pg_backup\physical" "C:\Program Files\PostgreSQL\18\data"

:: 4. 서비스 재시작
net start postgresql-x64-18

echo 데이터 복원 완료
pause
