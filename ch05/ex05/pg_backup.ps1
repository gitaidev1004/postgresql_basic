# =========================================================
# PostgreSQL 자동 백업 PowerShell 스크립트
# =========================================================

# 현재 날짜와 시간 변수
$DATE = Get-Date -Format "yyyyMMdd_HHmm"

# 백업 경로
$BACKUP_DIR = "C:\backup"
$BACKUP_FILE = Join-Path $BACKUP_DIR "mydb_$DATE.backup"

# 데이터베이스 정보
$DB_USER = "postgres"
$DB_NAME = "mydb"

# pg_dump 실행
pg_dump -U $DB_USER -F c -b -v -f $BACKUP_FILE $DB_NAME

Write-Host "백업 완료: $BACKUP_FILE"
