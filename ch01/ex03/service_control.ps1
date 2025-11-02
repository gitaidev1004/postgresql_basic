# PostgreSQL 서비스 제어 스크립트
param (
    [Parameter(Mandatory=$true)]
    [ValidateSet("start", "stop", "restart", "status")]
    [string]$action
)

$serviceName = "postgresql-x64-18"

switch ($action) {
    "start" {
        Start-Service $serviceName
        Write-Host "PostgreSQL 서비스가 시작되었습니다."
    }
    "stop" {
        Stop-Service $serviceName
        Write-Host "PostgreSQL 서비스가 중지되었습니다."
    }
    "restart" {
        Restart-Service $serviceName
        Write-Host "PostgreSQL 서비스가 재시작되었습니다."
    }
    "status" {
        Get-Service $serviceName | Select-Object Name, Status
    }
}
