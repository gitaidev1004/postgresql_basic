# PostgreSQL PATH 등록 스크립트
$pgPath = "C:\Program Files\PostgreSQL\18\bin"
$envPath = [Environment]::GetEnvironmentVariable("Path", "Machine")

if ($envPath -notlike "*$pgPath*") {
    [Environment]::SetEnvironmentVariable("Path", "$envPath;$pgPath", "Machine")
    Write-Host "PostgreSQL bin 경로가 PATH에 추가되었습니다: $pgPath"
} else {
    Write-Host "이미 PATH에 PostgreSQL 경로가 존재합니다."
}
