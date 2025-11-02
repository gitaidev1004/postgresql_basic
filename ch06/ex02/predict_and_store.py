# predict_and_store.py
# Example script that pretends to run predictions and stores them into the predictions table.
# In practice, replace mock predictions with real model outputs (e.g., sklearn predict).
import psycopg
import os
import random
import pandas as pd

DSN = os.getenv('AI_DB_DSN', "dbname=ai_project user=postgres password=yourpassword host=localhost port=5432")

def fetch_entities(conn, limit=10):
    with conn.cursor() as cur:
        cur.execute("SELECT DISTINCT entity_id FROM features ORDER BY ts DESC LIMIT %s;", (limit,))
        rows = cur.fetchall()
        return [r[0] for r in rows]

def store_prediction(conn, entity_id, model_id, pred_val, pred_label, score):
    with conn.cursor() as cur:
        cur.execute(
            "INSERT INTO predictions (entity_id, model_id, predicted_value, predicted_label, score) VALUES (%s,%s,%s,%s,%s);",
            (entity_id, model_id, pred_val, pred_label, score)
        )
    conn.commit()

def main():
    with psycopg.connect(DSN) as conn:
        ents = fetch_entities(conn, limit=20)
        print('Entities to predict:', ents)
        model_id = 1  # change as needed
        for e in ents:
            # mock prediction
            pred_val = random.random()
            pred_label = pred_val > 0.5
            score = pred_val
            store_prediction(conn, e, model_id, pred_val, pred_label, score)
        print('Stored mock predictions.')

if __name__ == '__main__':
    main()
