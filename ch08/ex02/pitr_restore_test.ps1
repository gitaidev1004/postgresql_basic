# pitr_restore_test.ps1
# 특정 시점까지 복구(Point-In-Time Recovery) 테스트

$PGDATA = "C:\PostgreSQL\data"
$PGDATA_PITR = "C:\PostgreSQL\data_pitr"
$WAL_ARCHIVE = "C:\PostgreSQL\wal_archive"
$PGSERVICE = "postgresql-x64-15"

# PostgreSQL 종료
Stop-Service $PGSERVICE
Write-Host "PostgreSQL 서비스 중지 완료."

# PITR용 데이터 디렉터리 복사
Copy-Item -Recurse -Path $PGDATA -Destination $PGDATA_PITR
Write-Host "데이터 디렉터리 복사 완료."

# recovery.conf 또는 postgresql.auto.conf 설정
$RecoveryConf = Join-Path $PGDATA_PITR "recovery.conf"
@"
restore_command = 'copy ""$WAL_ARCHIVE\%f"" "%p"'
recovery_target_time = '2025-10-22 15:30:00'
"@ | Set-Content $RecoveryConf

Write-Host "recovery.conf 작성 완료. 복구 시점: 2025-10-22 15:30:00"

# PITR용 서비스 시작
Start-Service $PGSERVICE
Write-Host "PostgreSQL PITR 테스트 시작 완료."
