# db_utils.py
# small helper to call refresh functions from Python (uses psycopg)
import os
import psycopg
DSN = os.getenv('AI_DB_DSN', "dbname=ai_project user=postgres password=yourpassword host=localhost port=5432")

def call_full_refresh():
    with psycopg.connect(DSN) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT refresh_user_aggregates_full();")
            conn.commit()

def call_incremental():
    with psycopg.connect(DSN) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT refresh_user_aggregates_incremental();")
            moved = cur.fetchone()[0] if cur.rowcount else None
            conn.commit()
            return moved

if __name__ == '__main__':
    print('Calling full refresh...')
    call_full_refresh()
    print('Calling incremental refresh...')
    print('Moved rows:', call_incremental())
