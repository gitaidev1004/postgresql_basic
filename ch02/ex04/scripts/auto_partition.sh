#!/usr/bin/env bash
# auto_partition.sh
# 설명: 현재 달부터 N개월(기본 3개월) 앞까지 orders 테이블 월별 파티션을 생성.
# 사용법: ./auto_partition.sh [months_ahead]
# 예: ./auto_partition.sh 6

set -euo pipefail

# 환경변수 (환경에 맞게 설정)
PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-postgres}"
PGDATABASE="${PGDATABASE:-shopdb}"

# 파티션 생성 범위 (기본 3개월)
MONTHS_AHEAD="${1:-3}"

# psql 접속 커맨드
PSQL="psql -h ${PGHOST} -p ${PGPORT} -U ${PGUSER} -d ${PGDATABASE} -At -c"

# 오늘 날짜 기준 월 첫일 구하기 (YYYY-MM-01)
start_date=$(date '+%Y-%m-01')

for i in $(seq 0 $((MONTHS_AHEAD - 1))); do
  part_start=$(date -d "${start_date} +${i} month" '+%Y-%m-01')
  part_end=$(date -d "${part_start} +1 month" '+%Y-%m-01')
  part_name="orders_$(date -d "${part_start}" '+%Y_%m')"

  sql=$(cat <<EOF
DO \$\$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE c.relkind = 'r' AND c.relname = '${part_name}' AND n.nspname = 'public'
  ) THEN
    EXECUTE format(
      'CREATE TABLE IF NOT EXISTS %I PARTITION OF public.orders FOR VALUES FROM (''%s'') TO (''%s'')',
      '${part_name}', '${part_start}', '${part_end}'
    );
  END IF;
END
\$\$;
EOF
)
  echo "Creating partition ${part_name} for ${part_start} -> ${part_end} ..."
  PGPASSWORD="${PGPASSWORD:-}" ${PSQL} "${sql}"
done

echo "Done. Created partitions up to ${MONTHS_AHEAD} months ahead (from ${start_date})."
