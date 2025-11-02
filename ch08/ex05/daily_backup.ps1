# daily_backup.ps1
# Daily PostgreSQL logical backup script for Windows
# Usage: Run under a scheduled service account. Ensure pg_dump is on PATH or set $pgDumpPath.
# Secure credential handling: store DB password in Windows Credential Manager or set env var PGPASSWORD before running.
# This script writes logs to C:\backup\logs\ and backup files to C:\backup\dumps\ by default.

# --- Configuration ---
$pgDumpPath = "C:\Program Files\PostgreSQL\16\bin\pg_dump.exe"  # adjust if needed
$backupDir = "C:\backup\dumps"
$logDir = "C:\backup\logs"
$dbName = "mydb"
$dbUser = "svc_user"
$host = "localhost"
$port = 5432

# Create directories if not exist
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $logDir -Force | Out-Null

# Get password: prefer Windows Credential Manager (CredentialManager module) if available, else use env var PGPASSWORD
$pgPassword = $null
try {
    if (Get-Module -ListAvailable -Name CredentialManager) {
        Import-Module CredentialManager -ErrorAction Stop
        $cred = Get-StoredCredential -Target "pg_$dbUser"
        if ($cred) { $pgPassword = $cred.GetNetworkCredential().Password }
    }
} catch {
    Write-Host "CredentialManager module not available or failed: $_"
}

if (-not $pgPassword) {
    # Fallback to environment variable (set PGPASSWORD in scheduled task's environment)
    $pgPassword = $env:PGPASSWORD
}

if (-not $pgPassword) {
    Write-Host "No DB password available. Set credential in Windows Credential Manager (target: pg_$dbUser) or set PGPASSWORD env var."
    exit 1
}

# Prepare filenames and log
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$dumpFile = Join-Path $backupDir "$($dbName)_$timestamp.dump"
$logFile = Join-Path $logDir "daily_backup_$timestamp.log"

# Execute pg_dump (custom format) with environment variable to avoid showing password on commandline
$env:PGPASSWORD = $pgPassword
$pgArgs = @("-U",$dbUser,"-h",$host,"-p",$port.ToString(),"-F","c","-b","-v","-f",$dumpFile,$dbName)

Write-Output "Starting pg_dump: $timestamp" | Out-File -FilePath $logFile -Encoding utf8
try {
    & $pgDumpPath @pgArgs 2>&1 | Tee-Object -FilePath $logFile -Append
    if ($LASTEXITCODE -eq 0) {
        Write-Output "Backup completed successfully: $dumpFile" | Out-File -FilePath $logFile -Append
    } else {
        Write-Output "pg_dump failed with exit code $LASTEXITCODE" | Out-File -FilePath $logFile -Append
        # Optional: Send email/alert here
    }
} catch {
    Write-Output "Exception during pg_dump: $_" | Out-File -FilePath $logFile -Append
} finally {
    # Clear sensitive env var
    Remove-Item Env:\PGPASSWORD -ErrorAction SilentlyContinue
}

# Optionally implement retention: keep last N backups (e.g., 14)
$keep = 14
Get-ChildItem -Path $backupDir -Filter "$($dbName)_*.dump" | Sort-Object LastWriteTime -Descending | Select-Object -Skip $keep | Remove-Item -Force -ErrorAction SilentlyContinue
