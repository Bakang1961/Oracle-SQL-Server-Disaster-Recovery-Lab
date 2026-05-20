#!/bin/bash
# =============================================================================
# rman_level0.sh — Oracle RMAN Level 0 (Full) Backup
# Author: Bakang Radithobane
# Description: Full database backup with archivelog management, encryption,
#              and retention policy enforcement.
# =============================================================================

set -euo pipefail

# --- Configuration ---
ORACLE_SID="${ORACLE_SID:-ORCL}"
BACKUP_BASE="/backup/oracle"
BACKUP_DIR="${BACKUP_BASE}/level0/$(date +%Y%m%d_%H%M%S)"
LOG_DIR="/var/log/oracle/backup"
LOG_FILE="${LOG_DIR}/rman_level0_$(date +%Y%m%d_%H%M%S).log"
RETENTION_DAYS=7
ENCRYPTION_WALLET="/etc/oracle/wallet"

# --- Setup ---
mkdir -p "${BACKUP_DIR}" "${LOG_DIR}"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "${LOG_FILE}"; }

log "INFO: Starting RMAN Level 0 backup for SID=${ORACLE_SID}"
log "INFO: Backup destination: ${BACKUP_DIR}"

# --- RMAN Execution ---
rman target / log="${LOG_FILE}" append <<RMAN_SCRIPT

RUN {
  -- Encryption
  SET ENCRYPTION ON IDENTIFIED BY "DrLabEncrypt#2024" ONLY;

  -- Allocate channels
  ALLOCATE CHANNEL ch1 DEVICE TYPE DISK FORMAT '${BACKUP_DIR}/%U';
  ALLOCATE CHANNEL ch2 DEVICE TYPE DISK FORMAT '${BACKUP_DIR}/%U';

  -- Retention policy
  CONFIGURE RETENTION POLICY TO RECOVERY WINDOW OF ${RETENTION_DAYS} DAYS;
  CONFIGURE BACKUP OPTIMIZATION ON;

  -- Full database backup
  BACKUP INCREMENTAL LEVEL 0
    DATABASE
    INCLUDE CURRENT CONTROLFILE
    PLUS ARCHIVELOG DELETE INPUT
    TAG 'LEVEL0_$(date +%Y%m%d)';

  -- Backup SPFILE
  BACKUP SPFILE TAG 'SPFILE_$(date +%Y%m%d)';

  -- Crosscheck and delete expired
  CROSSCHECK BACKUP;
  DELETE NOPROMPT EXPIRED BACKUP;
  DELETE NOPROMPT OBSOLETE;

  RELEASE CHANNEL ch1;
  RELEASE CHANNEL ch2;
}

-- Validate the backup just taken
VALIDATE BACKUPSET ALL;

RMAN_SCRIPT

RMAN_EXIT=$?

if [ ${RMAN_EXIT} -eq 0 ]; then
  log "INFO: Level 0 backup completed successfully."
  log "INFO: Backup size: $(du -sh ${BACKUP_DIR} | cut -f1)"
else
  log "ERROR: RMAN backup failed with exit code ${RMAN_EXIT}."
  exit ${RMAN_EXIT}
fi

# --- Cleanup old backups beyond retention ---
log "INFO: Purging backups older than ${RETENTION_DAYS} days..."
find "${BACKUP_BASE}/level0" -maxdepth 1 -type d -mtime +${RETENTION_DAYS} -exec rm -rf {} + 2>/dev/null || true

log "INFO: Backup script completed. Log: ${LOG_FILE}"
