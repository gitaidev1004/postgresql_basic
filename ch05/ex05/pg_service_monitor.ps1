# =========================================================
# PostgreSQL 서비스 상태 점검 및 자동 재시작
# =========================================================

# 서비스 이름
$SERVICE_NAME = "postgresql-x64-18"

# 서비스 상태 확인
$svc = Get-Service -Name $SERVICE_NAME

if ($svc.Status -ne 'Running') {
    Write-Host "서비스가 중단됨. 자동 재시작 시도..."
    Start-Service $SERVICE_NAME
    Write-Host "서비스 재시작 완료"
} else {
    Write-Host "서비스 정상 작동 중"
}
