# ================================
# File: daily_pg_dump.ps1
# 목적: PostgreSQL 데이터베이스 논리 백업 자동화
# 작성자: ChatGPT
# ================================

$pgUser = "postgres"
$dbName = "mydb"
$backupDir = "C:\backup"
$logDir = "$backupDir\log"
$dateTag = Get-Date -Format "yyyyMMdd_HHmm"
$dumpFile = "$backupDir\full_backup_$dateTag.dump"
$logFile = "$logDir\backup_$dateTag.log"

if (!(Test-Path $backupDir)) { New-Item -ItemType Directory -Path $backupDir | Out-Null }
if (!(Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }

Write-Host "[$(Get-Date)] PostgreSQL 논리 백업 시작..."
$cmd = "pg_dump -U $pgUser -F c -b -v -f `"$dumpFile`" $dbName"
Invoke-Expression $cmd *> $logFile 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "[$(Get-Date)] 백업 성공 ✅ : $dumpFile"
} else {
    Write-Host "[$(Get-Date)] 백업 실패 ❌ 로그 확인: $logFile"
}

Get-ChildItem $backupDir -Filter "*.dump" | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | Remove-Item -Force
Write-Host "[$(Get-Date)] 7일 이상된 백업 자동 삭제 완료."
