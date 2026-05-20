# =============================================================================
# full_backup.ps1 — SQL Server Full Backup with Encryption & Retention
# Author: Bakang Radithobane
# Description: Full database backup to network share with TDE, checksum
#              verification, and automated retention cleanup.
# =============================================================================

param(
    [string]$SqlInstance   = "localhost",
    [string]$DatabaseName  = "ALL",
    [string]$BackupRoot    = "\\BACKUPSERVER\SQLBackups",
    [int]$RetentionDays    = 14,
    [string]$EncryptionCert = "DR_BackupCert"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# --- Logging ---
$LogDir  = "C:\Logs\SQLBackup"
$LogFile = Join-Path $LogDir "full_backup_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $entry = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"
    Write-Host $entry
    Add-Content -Path $LogFile -Value $entry
}

Write-Log "Starting SQL Server full backup | Instance: $SqlInstance | DB: $DatabaseName"

# --- Get databases to back up ---
$query = if ($DatabaseName -eq "ALL") {
    "SELECT name FROM sys.databases WHERE state_desc = 'ONLINE' AND name NOT IN ('tempdb')"
} else {
    "SELECT name FROM sys.databases WHERE name = '$DatabaseName' AND state_desc = 'ONLINE'"
}

$databases = Invoke-Sqlcmd -ServerInstance $SqlInstance -Query $query

if (-not $databases) {
    Write-Log "No databases found to back up." "ERROR"
    exit 1
}

$results = @()

foreach ($db in $databases) {
    $dbName    = $db.name
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupDir = Join-Path $BackupRoot "$dbName\FULL"
    $backupFile = Join-Path $backupDir "${dbName}_FULL_${timestamp}.bak"

    New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

    Write-Log "Backing up: $dbName -> $backupFile"
    $startTime = Get-Date

    try {
        $backupQuery = @"
BACKUP DATABASE [$dbName]
TO DISK = N'$backupFile'
WITH
    COMPRESSION,
    CHECKSUM,
    STATS = 10,
    ENCRYPTION (
        ALGORITHM = AES_256,
        SERVER CERTIFICATE = [$EncryptionCert]
    ),
    DESCRIPTION = 'Full backup - DR Lab - $(Get-Date -Format "yyyy-MM-dd")',
    NAME = '${dbName} Full Backup $(Get-Date -Format "yyyy-MM-dd")';

-- Verify backup integrity
RESTORE VERIFYONLY FROM DISK = N'$backupFile' WITH CHECKSUM;
"@
        Invoke-Sqlcmd -ServerInstance $SqlInstance -Query $backupQuery -QueryTimeout 3600

        $duration = (Get-Date) - $startTime
        $sizeMB   = [math]::Round((Get-Item $backupFile).Length / 1MB, 2)

        Write-Log "✅ $dbName backup complete | Size: ${sizeMB}MB | Duration: $($duration.TotalMinutes.ToString('F2')) min"
        $results += [PSCustomObject]@{ Database=$dbName; Status="PASS"; SizeMB=$sizeMB; DurationMin=$duration.TotalMinutes.ToString("F2") }

    } catch {
        Write-Log "❌ Backup FAILED for ${dbName}: $_" "ERROR"
        $results += [PSCustomObject]@{ Database=$dbName; Status="FAIL"; SizeMB=0; DurationMin=0 }
    }
}

# --- Retention cleanup ---
Write-Log "Purging backups older than $RetentionDays days..."
Get-ChildItem -Path $BackupRoot -Recurse -Filter "*.bak" |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$RetentionDays) } |
    ForEach-Object {
        Write-Log "Removing expired backup: $($_.FullName)"
        Remove-Item $_.FullName -Force
    }

# --- Summary ---
Write-Log "=== BACKUP SUMMARY ==="
$results | ForEach-Object { Write-Log "$($_.Database) | $($_.Status) | $($_.SizeMB)MB | $($_.DurationMin)min" }

$failCount = ($results | Where-Object { $_.Status -eq "FAIL" }).Count
if ($failCount -gt 0) {
    Write-Log "$failCount backup(s) failed. Check log: $LogFile" "ERROR"
    exit 1
}

Write-Log "All backups completed successfully. Log: $LogFile"
