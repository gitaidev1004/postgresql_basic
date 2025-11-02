param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("start","stop","restart","status")]
    [string]$action
)

$serviceName = "postgresql-x64-18"

switch ($action) {
    "start" { Start-Service $serviceName; Write-Host "서비스 시작됨" }
    "stop" { Stop-Service $serviceName; Write-Host "서비스 중지됨" }
    "restart" { Restart-Service $serviceName; Write-Host "서비스 재시작됨" }
    "status" { Get-Service $serviceName | Select-Object Name, Status }
}
