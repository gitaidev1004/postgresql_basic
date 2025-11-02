# =========================================================
# PostgreSQL 로그 자동 정리 (7일 이전 파일 삭제)
# =========================================================

$LOG_DIR = "C:\Program Files\PostgreSQL\log"

Get-ChildItem $LOG_DIR -Recurse | 
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | 
    Remove-Item -Force

Write-Host "7일 이전 로그 파일 삭제 완료"
