@echo off
REM PostgreSQL 서비스 제어 명령
net stop postgresql-x64-18
net start postgresql-x64-18
pause
