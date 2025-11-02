# vacuum_analyze.ps1
# Run VACUUM ANALYZE on the target database or specific tables. Intended to be run during low-traffic periods.
# Ensure psql is on PATH or set $psqlPath.
# Usage: schedule weekly/daily depending on workload.

# --- Configuration ---
$psqlPath = "C:\Program Files\PostgreSQL\16\bin\psql.exe"
$dbName = "mydb"
$dbUser = "svc_user"
$host = "localhost"
$port = 5432
$logDir = "C:\backup\logs"
$tableList = @()  # leave empty to vacuum entire DB, or set to e.g. @("users","orders")

New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logFile = Join-Path $logDir "vacuum_analyze_$timestamp.log"

# Get password from env or Credential Manager
$pgPassword = $env:PGPASSWORD
if (-not $pgPassword) {
    try {
        if (Get-Module -ListAvailable -Name CredentialManager) {
            Import-Module CredentialManager -ErrorAction Stop
            $cred = Get-StoredCredential -Target "pg_$dbUser"
            if ($cred) { $pgPassword = $cred.GetNetworkCredential().Password }
        }
    } catch { }
}

if (-not $pgPassword) {
    Write-Output "No DB password found in PGPASSWORD env or Credential Manager; exiting." | Out-File -FilePath $logFile -Append
    exit 1
}

$env:PGPASSWORD = $pgPassword

try {
    if ($tableList.Count -eq 0) {
        # VACUUM ANALYZE for whole DB
        & $psqlPath -U $dbUser -h $host -p $port -d $dbName -c "VACUUM (VERBOSE, ANALYZE);" 2>&1 | Tee-Object -FilePath $logFile -Append
    } else {
        foreach ($t in $tableList) {
            & $psqlPath -U $dbUser -h $host -p $port -d $dbName -c "VACUUM (VERBOSE, ANALYZE) $t;" 2>&1 | Tee-Object -FilePath $logFile -Append
        }
    }
    if ($LASTEXITCODE -eq 0) {
        Write-Output "VACUUM ANALYZE completed." | Out-File -FilePath $logFile -Append
    } else {
        Write-Output "VACUUM ANALYZE failed with exit code $LASTEXITCODE" | Out-File -FilePath $logFile -Append
    }
} catch {
    Write-Output "Exception during VACUUM ANALYZE: $_" | Out-File -FilePath $logFile -Append
} finally {
    Remove-Item Env:\PGPASSWORD -ErrorAction SilentlyContinue
}
