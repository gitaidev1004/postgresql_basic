#!/usr/bin/env bash
# cron_backup_task.sh
# 일일 백업 스크립트 예시: pg_dump (커스텀 압축 포맷)으로 백업하고 보존 정책을 적용
# 설치/설정: 이 스크립트를 root 또는 백업 전용 계정의 cron에 등록하세요.
#
# 예 cron (매일 02:00): 0 2 * * * /path/to/cron_backup_task.sh >> /var/log/pg_backup.log 2>&1

set -euo pipefail

# 환경 (운영에 맞게)
PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-pg_backup}"   # pg_backup 계정 권장
PGDATABASE="${PGDATABASE:-shopdb}"
BACKUP_DIR="${BACKUP_DIR:-/var/backups/postgres}"
RETENTION_DAYS="${RETENTION_DAYS:-14}"   # 보존 기간(일)
TIMESTAMP=$(date '+%F_%H%M%S')
OUTFILE="${BACKUP_DIR}/${PGDATABASE}_${TIMESTAMP}.dump"

# Create backup dir if not exists
mkdir -p "${BACKUP_DIR}"
chmod 700 "${BACKUP_DIR}"

echo "[$(date '+%F %T')] Starting backup of ${PGDATABASE} to ${OUTFILE}"

# pg_dump (custom format, compressed)
PGPASSWORD="${PGPASSWORD:-}" pg_dump -h "${PGHOST}" -p "${PGPORT}" -U "${PGUSER}" -Fc -d "${PGDATABASE}" -f "${OUTFILE}"

if [ $? -eq 0 ]; then
  echo "[$(date '+%F %T')] Backup completed: ${OUTFILE}"
else
  echo "[$(date '+%F %T')] Backup failed" >&2
  exit 2
fi

# 유효성 검사(옵션): pg_restore --list ${OUTFILE} >/dev/null

# 보존 정책: 오래된 백업 삭제
echo "Removing backups older than ${RETENTION_DAYS} days in ${BACKUP_DIR}"
find "${BACKUP_DIR}" -type f -name "${PGDATABASE}_*.dump" -mtime +"${RETENTION_DAYS}" -print -delete

echo "[$(date '+%F %T')] Cleanup done."
