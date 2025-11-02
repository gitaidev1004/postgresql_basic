# maintenance_tasks.ps1
# PowerShell script to run VACUUM ANALYZE, REINDEX (optionally), and CLUSTER (optionally) during a maintenance window.
# WARNING: REINDEX (database) and VACUUM FULL / CLUSTER may lock tables; schedule during low-traffic periods.
# Configure paths, credentials, and what operations to perform below.

# --- Configuration ---
$psqlPath = "C:\Program Files\PostgreSQL\16\bin\psql.exe"
$dbName = "mydb"
$dbUser = "svc_user"
$host = "localhost"
$port = 5432
$logDir = "C:\backup\logs"
$performReindex = $false      # set to $true to run REINDEX TABLE on listed tables
$performCluster = $false      # set to $true to run CLUSTER on listed tables
$tableList = @("users","orders")  # tables for selective maintenance (empty = whole DB for VACUUM ANALYZE)

# Ensure log dir exists
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logFile = Join-Path $logDir "maintenance_$timestamp.log"

# Obtain password from Credential Manager or environment
$pgPassword = $env:PGPASSWORD
try {
    if (-not $pgPassword -and (Get-Module -ListAvailable -Name CredentialManager)) {
        Import-Module CredentialManager -ErrorAction Stop
        $cred = Get-StoredCredential -Target "pg_$dbUser"
        if ($cred) { $pgPassword = $cred.GetNetworkCredential().Password }
    }
} catch { }

if (-not $pgPassword) {
    Write-Output "No DB password available. Set PGPASSWORD env var or store credential in Windows Credential Manager." | Out-File -FilePath $logFile -Append
    exit 1
}
$env:PGPASSWORD = $pgPassword

# Run VACUUM ANALYZE
try {
    if ($tableList.Count -eq 0) {
        & $psqlPath -U $dbUser -h $host -p $port -d $dbName -c "VACUUM (VERBOSE, ANALYZE);" 2>&1 | Tee-Object -FilePath $logFile -Append
    } else {
        foreach ($t in $tableList) {
            & $psqlPath -U $dbUser -h $host -p $port -d $dbName -c "VACUUM (VERBOSE, ANALYZE) $t;" 2>&1 | Tee-Object -FilePath $logFile -Append
        }
    }
    Write-Output "VACUUM ANALYZE completed." | Out-File -FilePath $logFile -Append
} catch {
    Write-Output "VACUUM ANALYZE error: $_" | Out-File -FilePath $logFile -Append
}

# Optionally run REINDEX on listed tables
if ($performReindex) {
    try {
        foreach ($t in $tableList) {
            & $psqlPath -U $dbUser -h $host -p $port -d $dbName -c "REINDEX TABLE $t;" 2>&1 | Tee-Object -FilePath $logFile -Append
        }
        Write-Output "REINDEX completed." | Out-File -FilePath $logFile -Append
    } catch {
        Write-Output "REINDEX error: $_" | Out-File -FilePath $logFile -Append
    }
}

# Optionally run CLUSTER on listed tables (locks table)
if ($performCluster) {
    try {
        foreach ($t in $tableList) {
            & $psqlPath -U $dbUser -h $host -p $port -d $dbName -c "CLUSTER $t;" 2>&1 | Tee-Object -FilePath $logFile -Append
        }
        Write-Output "CLUSTER completed." | Out-File -FilePath $logFile -Append
    } catch {
        Write-Output "CLUSTER error: $_" | Out-File -FilePath $logFile -Append
    }
}

# Cleanup
Remove-Item Env:\PGPASSWORD -ErrorAction SilentlyContinue

# Retention: Keep last 30 maintenance logs
$keep = 30
Get-ChildItem -Path $logDir -Filter "maintenance_*.log" | Sort-Object LastWriteTime -Descending | Select-Object -Skip $keep | Remove-Item -Force -ErrorAction SilentlyContinue
