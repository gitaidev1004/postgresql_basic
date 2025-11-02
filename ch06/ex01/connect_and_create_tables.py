# connect_and_create_tables.py
# Python script using psycopg (psycopg3) to create tables and insert sample data.
# Usage: python connect_and_create_tables.py
# Ensure you have psycopg installed in your environment: pip install psycopg[binary]

import psycopg
from psycopg.rows import dict_row

DSN = "dbname=ai_project user=postgres password=yourpassword host=localhost port=5432"

create_sql = open("create_tables.sql", "r", encoding="utf-8").read()
sample_sql = open("sample_data.sql", "r", encoding="utf-8").read()

def main():
    with psycopg.connect(DSN) as conn:
        with conn.cursor() as cur:
            print('Creating tables...')
            cur.execute(create_sql)
            conn.commit()
            print('Inserting sample data...')
            cur.execute(sample_sql)
            conn.commit()
            print('Done.')

if __name__ == '__main__':
    main()
