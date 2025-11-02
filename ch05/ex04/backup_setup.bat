:: ======================================================
:: PostgreSQL 백업 디렉터리 구조 생성
:: ======================================================

@echo off
echo PostgreSQL 백업 폴더 생성

:: 루트 백업 폴더
mkdir C:\pg_backup

:: 논리 백업 전용 폴더
mkdir C:\pg_backup\logical

:: 물리 백업 전용 폴더
mkdir C:\pg_backup\physical

:: 로그 폴더
mkdir C:\pg_backup\log

echo 백업 폴더 생성 완료
pause
