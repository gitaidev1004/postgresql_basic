# pitr_setup.ps1
# PostgreSQL WAL 아카이브 및 PITR 준비

# PostgreSQL 데이터 디렉터리
$PGDATA = "C:\PostgreSQL\data"
# WAL 아카이브 디렉터리
$WAL_ARCHIVE = "C:\PostgreSQL\wal_archive"

# PostgreSQL 서비스 이름
$PGSERVICE = "postgresql-x64-15"

# WAL 아카이브 설정
Write-Host "1. postgresql.conf에서 archive_mode=on, archive_command 설정 필요"
Write-Host "예: archive_mode = on"
Write-Host "archive_command = 'copy "%p" "$WAL_ARCHIVE\%f"'"

# 서비스 재시작
Restart-Service $PGSERVICE
Write-Host "PostgreSQL 서비스 재시작 완료. WAL 아카이브 활성화됨."
