# pitr_restore_test.ps1
# PITR restore test script: restore a given base backup + WAL archive up to a specified target_time (or recent time).
# WARNING: This script will stop the PostgreSQL service and overwrite PGDATA for testing. Use on a test server, NOT production.
# Ensure pg_restore/psql/pg_basebackup are available.
# Usage: configure $baseBackupDir and $walArchiveDir paths, set $recoveryTargetTime if desired.

# --- Configuration ---
$pgServiceName = "postgresql-x64-16"   # adjust to your service name
$baseBackupDir = "D:\pg_backup\base"  # path where pg_basebackup tar was extracted or stored
$walArchiveDir = "D:\pg_backup\archive" # path where WAL files are archived
$pgDataDir = "C:\Program Files\PostgreSQL\16\data"  # actual PGDATA (will be overwritten - test only)
$recoveryTargetTime = ""  # e.g. "2025-10-22 15:30:00" or leave empty to use latest recovery

# Stop postgres service
Write-Output "Stopping PostgreSQL service..."
Stop-Service -Name $pgServiceName -Force -ErrorAction Stop

# Clear current data directory (BE CAREFUL)
Write-Output "Clearing PGDATA: $pgDataDir ..."
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue -Path "$pgDataDir\*"

# Copy base backup into PGDATA
Write-Output "Restoring base backup from $baseBackupDir ..."
Copy-Item -Path "$baseBackupDir\*" -Destination $pgDataDir -Recurse -Force

# Create recovery.signal (Postgres 12+) or recovery.conf for older versions, and set restore_command + recovery_target_time
$autoConf = Join-Path $pgDataDir "postgresql.auto.conf"
$restoreCmd = "restore_command = 'copy ""$walArchiveDir\%f"" ""%p""'"
Add-Content -Path $autoConf -Value $restoreCmd
if ($recoveryTargetTime -ne "") {
    Add-Content -Path $autoConf -Value ("recovery_target_time = '" + $recoveryTargetTime + "'")
}
# Create a recovery.signal file to trigger recovery mode (for Postgres 12+)
$signalFile = Join-Path $pgDataDir "recovery.signal"
New-Item -Path $signalFile -ItemType File -Force | Out-Null

# Start postgres service
Write-Output "Starting PostgreSQL service..."
Start-Service -Name $pgServiceName

Write-Output "Waiting for PostgreSQL to start and complete recovery... (monitor logs for progress)"
Start-Sleep -Seconds 20

# After recovery, you can run validation queries (user should customize)
Write-Output "Recovery initiated. Please verify data with SQL checks."
Write-Output "Example: psql -U postgres -d mydb -c 'SELECT count(*) FROM sales_log;'"

# Note: Cleanup: remove recovery.signal or restore original PGDATA after testing
