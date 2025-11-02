:: PostgreSQL 서비스 재시작 (Windows)
net stop postgresql-x64-18
net start postgresql-x64-18

:: 또는 데이터 디렉토리 직접 reload
pg_ctl reload -D "C:\Program Files\PostgreSQL\18\data"
