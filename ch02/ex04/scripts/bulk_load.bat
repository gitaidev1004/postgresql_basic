@echo off
:: ==========================================
:: bulk_load.bat
:: PostgreSQL COPY 명령을 이용한 대량 CSV 적재 예시
:: ==========================================
:: 사용법:
::   bulk_load.bat "C:\path\to\member.csv"
::
:: 작성자: 건양
:: 버전: 1.0
:: 환경: PostgreSQL 18.x / Windows 10+
:: ==========================================

setlocal

:: === PostgreSQL 접속 정보 ===
set PGHOST=localhost
set PGPORT=5432
set PGUSER=postgres
set PGDATABASE=shopdb
set PGPASSWORD=your_password_here

:: === 인자 확인 ===
if "%~1"=="" (
    echo 사용법: %~nx0 "C:\path\to\member.csv"
    exit /b 1
)

set CSVFILE=%~1

:: === 파일 존재 여부 확인 ===
if not exist "%CSVFILE%" (
    echo [오류] CSV 파일을 찾을 수 없습니다: "%CSVFILE%"
    exit /b 1
)

echo ==========================================
echo  PostgreSQL CSV Bulk Load 시작
echo  대상 파일: %CSVFILE%
echo ==========================================

:: === COPY 명령 실행 ===
psql -h %PGHOST% -p %PGPORT% -U %PGUSER% -d %PGDATABASE% -v csvfile="'%CSVFILE%'" -c ^
"\copy member (email, name, profile, created_at) FROM :csvfile CSV HEADER;"

if %errorlevel%==0 (
    echo [성공] CSV 데이터가 성공적으로 적재되었습니다.
) else (
    echo [실패] COPY 명령 실행 중 오류 발생.
    exit /b %errorlevel%
)

echo.
echo ==========================================
echo  [권장 후속 작업]
echo   1. 인덱스 상태 확인: psql -c "\di+"
echo   2. 제약조건 검사:   psql -c "\d member"
echo   3. 통계 갱신:       VACUUM ANALYZE member;
echo ==========================================

endlocal
pause
