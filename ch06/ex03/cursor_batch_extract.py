# cursor_batch_extract.py
# Use server-side cursor for batching large extracts with psycopg (psycopg3)
# Usage: python cursor_batch_extract.py
import os
import psycopg
import pandas as pd

DSN = os.getenv('AI_DB_DSN', "dbname=ai_project user=postgres password=yourpassword host=localhost port=5432")

BATCH_SIZE = 1000

def stream_query(query):
    with psycopg.connect(DSN) as conn:
        with conn.cursor(row_factory=psycopg.rows.dict_row) as cur:
            cur.execute(query)
            while True:
                rows = cur.fetchmany(BATCH_SIZE)
                if not rows:
                    break
                yield pd.DataFrame(rows)

def main():
    query = "SELECT * FROM vw_training_data;"
    total = 0
    for batch_df in stream_query(query):
        print('Batch size:', len(batch_df))
        total += len(batch_df)
        # process batch_df as needed
    print('Total rows processed:', total)

if __name__ == '__main__':
    main()
