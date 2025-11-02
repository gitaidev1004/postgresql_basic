#!/usr/bin/env bash
# partition_create_monthly.sh
# 사용법: ./partition_create_monthly.sh YYYY MM
# 예: ./partition_create_monthly.sh 2025 10

set -euo pipefail

if [ $# -lt 2 ]; then
  echo "Usage: $0 YYYY MM"
  exit 1
fi

YEAR="$1"
MONTH="$2"

# 환경변수(필요시 설정)
PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-postgres}"
PGDATABASE="${PGDATABASE:-shopdb}"

# 날짜 계산
start_date="${YEAR}-$(printf '%02d' "${MONTH}")-01"
end_date=$(date -d "${start_date} +1 month" '+%Y-%m-01')
part_name="orders_${YEAR}_$(printf '%02d' "${MONTH}")"

PSQL="psql -h ${PGHOST} -p ${PGPORT} -U ${PGUSER} -d ${PGDATABASE} -At -c"

sql=$(cat <<EOF
DO \$\$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE c.relkind = 'r' AND c.relname = '${part_name}' AND n.nspname = 'public'
  ) THEN
    CREATE TABLE IF NOT EXISTS ${part_name} PARTITION OF public.orders
      FOR VALUES FROM ('${start_date}') TO ('${end_date}');
  END IF;
END
\$\$;
EOF
)

echo "Creating partition ${part_name} for ${start_date} -> ${end_date}"
PGPASSWORD="${PGPASSWORD:-}" ${PSQL} "${sql}"
echo "Partition ${part_name} created (or already exists)."
