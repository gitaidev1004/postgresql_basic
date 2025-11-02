#!/usr/bin/env bash
# backup_restore.sh
# pg_dump / pg_restore 예시


PGHOST=localhost
PGPORT=5432
PGUSER=postgres
PGDATABASE=shopdb
OUT=shopdb_$(date +%F).dump


# 백업 (커스텀 포맷)
pg_dump -h $PGHOST -U $PGUSER -Fc -d $PGDATABASE -f $OUT


echo "Backup saved to $OUT"


# 복원 예시
# pg_restore -h $PGHOST -U $PGUSER -d newdb --clean --if-exists $OUT