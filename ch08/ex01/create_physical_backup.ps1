# ================================
# File: create_physical_backup.ps1
# 목적: PostgreSQL 물리 백업(데이터 디렉터리 복제)
# ================================

$pgService = "postgresql-x64-16"
$pgDataDir = "C:\Program Files\PostgreSQL\16\data"
$backupDir = "D:\pg_backup\data"
$dateTag = Get-Date -Format "yyyyMMdd_HHmm"
$backupTarget = "$backupDir\$dateTag"

if (!(Test-Path $backupDir)) { New-Item -ItemType Directory -Path $backupDir | Out-Null }

Write-Host "[$(Get-Date)] PostgreSQL 서비스 중단 중..."
net stop $pgService

Write-Host "[$(Get-Date)] 데이터 디렉터리 복제 중..."
xcopy "$pgDataDir" "$backupTarget" /E /I /H /Y

net start $pgService
Write-Host "[$(Get-Date)] PostgreSQL 서비스 재시작 완료 ✅"
Write-Host "[$(Get-Date)] 물리 백업 완료 ✅ 경로: $backupTarget"
