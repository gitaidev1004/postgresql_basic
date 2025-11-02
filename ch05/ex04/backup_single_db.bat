:: ======================================================
:: 단일 DB 논리적 백업
:: ======================================================
pg_dump -U postgres -F c -b -v -f "C:\pg_backup\logical\mydb.backup" mydb
echo mydb 백업 완료
pause
