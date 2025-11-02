# example_insert_model.py
# Inserts a model record into model_meta and records a score into model_scores.
# Usage: python example_insert_model.py
# Requires: psycopg[binary]

import psycopg
import json
import os

DSN = os.getenv('AI_DB_DSN', "dbname=ai_project user=postgres password=yourpassword host=localhost port=5432")

def insert_model(conn, name, algorithm, version, params=None, notes=None):
    with conn.cursor() as cur:
        cur.execute(
            "INSERT INTO model_meta (model_name, algorithm, version, params, notes) VALUES (%s,%s,%s,%s,%s) RETURNING model_id;",
            (name, algorithm, version, json.dumps(params) if params else None, notes)
        )
        model_id = cur.fetchone()[0]
        conn.commit()
        return model_id

def insert_score(conn, model_id, accuracy, f1, auc):
    with conn.cursor() as cur:
        cur.execute(
            "INSERT INTO model_scores (model_id, accuracy, f1_score, auc) VALUES (%s,%s,%s,%s);",
            (model_id, accuracy, f1, auc)
        )
        conn.commit()

def main():
    with psycopg.connect(DSN) as conn:
        print('Inserting model meta...')
        mid = insert_model(conn, 'churn_model', 'RandomForest', 'v1.0', params={'n_estimators':100}, notes='Initial experiment')
        print('Model ID:', mid)
        print('Inserting score...')
        insert_score(conn, mid, 0.87, 0.72, 0.89)
        print('Done.')

if __name__ == '__main__':
    main()
