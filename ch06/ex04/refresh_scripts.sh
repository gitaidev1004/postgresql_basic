#!/bin/bash
# refresh_scripts.sh
# Simple script to refresh materialized view and call full refresh function
# Usage: bash refresh_scripts.sh

PG_DB=${PG_DB:-ai_project}
PG_USER=${PG_USER:-postgres}
PG_HOST=${PG_HOST:-localhost}
PG_PORT=${PG_PORT:-5432}

echo "Refreshing user aggregates full..."
psql -U "$PG_USER" -d "$PG_DB" -c "SELECT refresh_user_aggregates_full();"

echo "Refreshing materialized view (concurrently)..."
psql -U "$PG_USER" -d "$PG_DB" -c "REFRESH MATERIALIZED VIEW CONCURRENTLY mv_training_data;"

echo "Done."
