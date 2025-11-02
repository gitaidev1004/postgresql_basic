:: ======================================================
:: PostgreSQL 방화벽 설정 및 포트 개방
:: 파일명: postgres_firewall_ssl_setup.bat
:: 작성일: 2025-10-25
:: 설명: Windows CLI를 통한 PostgreSQL 5432 포트 방화벽 개방
:: ======================================================

@echo off
echo PostgreSQL TCP 5432 포트 방화벽 규칙 추가
netsh advfirewall firewall add rule name="PostgreSQL Port 5432" dir=in action=allow protocol=TCP localport=5432
echo 방화벽 규칙 추가 완료
pause
