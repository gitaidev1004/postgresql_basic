#!/usr/bin/env bash
# bulk_load.sh
# COPY를 이용한 대량 적재 예시
# 사용법: ./bulk_load.sh /path/to/member.csv


PGHOST=localhost
PGPORT=5432
PGUSER=postgres
PGDATABASE=shopdb


if [ -z "$1" ]; then
echo "usage: $0 /path/to/member.csv"
exit 1
fi


csvfile="$1"


psql -h $PGHOST -U $PGUSER -d $PGDATABASE <<EOF
\copy member (email, name, profile, created_at) FROM '$csvfile' CSV HEADER;
EOF


# 대량 적재 후 인덱스/제약 상태 확인 및 VACUUM 분석 권장