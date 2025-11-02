#!/usr/bin/env bash
# bulk_load.sh - COPY를 이용한 대량 적재 예시
# 사용법: ./bulk_load.sh /path/to/users.csv

PGHOST=localhost
PGPORT=5432
PGUSER=postgres
PGDATABASE=shopdb

if [ -z "$1" ]; then
  echo "usage: $0 /path/to/users.csv"
  exit 1
fi

echo "Loading data from $1 into app_users table..."
psql -h $PGHOST -p $PGPORT -U $PGUSER -d $PGDATABASE -c "COPY app_users (email, name, created_at) FROM '$1' CSV HEADER;"
