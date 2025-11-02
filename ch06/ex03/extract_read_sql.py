# extract_read_sql.py
# Demonstrates reading training data into pandas via SQLAlchemy/pandas.read_sql
# Usage: python extract_read_sql.py
import os
import pandas as pd
from sqlalchemy import create_engine

DSN = os.getenv('AI_DB_URL', "postgresql+psycopg2://postgres:yourpassword@localhost:5432/ai_project")
engine = create_engine(DSN)

def load_training_df(limit=None):
    sql = "SELECT * FROM vw_training_data"
    if limit:
        sql += f" LIMIT {int(limit)}"
    df = pd.read_sql(sql, engine)
    print('Loaded rows:', len(df))
    print(df.head())
    return df

if __name__ == '__main__':
    load_training_df(limit=1000)
