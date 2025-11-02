#!/bin/sh
set -e
until pg_isready -h db -p 5432; do
  echo "Waiting for postgres..."
  sleep 1
done
psql "postgresql://svc_user:S3cureP@ss@db:5432/ai_service" -f /app/sql/schema.sql
psql "postgresql://svc_user:S3cureP@ss@db:5432/ai_service" -f /app/sql/plpgsql_functions.sql
echo "DB initialized."
