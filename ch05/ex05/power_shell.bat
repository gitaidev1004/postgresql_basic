:: 매일 새벽 2시에 백업 실행
schtasks /create /tn "PG_Backup" /tr "powershell.exe D:\postgresql\ch05\ex05\pg_backup.ps1" /sc daily /st 02:00

:: 매일 새벽 3시에 로그 정리 실행
schtasks /create /tn "PG_LogCleanup" /tr "powershell.exe D:\postgresql\ch05\ex05\pg_log_cleanup.ps1" /sc daily /st 03:00

:: 매시간 서비스 점검 실행
schtasks /create /tn "PG_ServiceMonitor" /tr "powershell.exe D:\postgresql\ch05\ex05\pg_service_monitor.ps1" /sc hourly /st 00:00
