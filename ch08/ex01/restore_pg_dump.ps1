# ================================
# File: restore_pg_dump.ps1
# 목적: PostgreSQL 논리 백업 파일을 새로운 DB로 복원
# ================================

$pgUser = "postgres"
$newDB = "mydb_restored"
$dumpFile = "C:\backup\full_backup_latest.dump"

$latestDump = Get-ChildItem "C:\backup" -Filter "*.dump" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($latestDump) { $dumpFile = $latestDump.FullName }

Write-Host "[$(Get-Date)] 복원 대상 DB 생성 중..."
createdb -U $pgUser $newDB

Write-Host "[$(Get-Date)] 백업 파일 복원 중..."
pg_restore -U $pgUser -d $newDB -v $dumpFile

if ($LASTEXITCODE -eq 0) {
    Write-Host "[$(Get-Date)] 복원 성공 ✅ 데이터베이스: $newDB"
} else {
    Write-Host "[$(Get-Date)] 복원 실패 ❌ 백업 파일 확인 필요: $dumpFile"
}
