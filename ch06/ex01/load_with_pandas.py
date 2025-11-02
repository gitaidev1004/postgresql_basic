# load_with_pandas.py
# Demonstrates reading a table into pandas and writing a DataFrame back to the database.
# Usage: python load_with_pandas.py
# Requires: pandas, sqlalchemy, psycopg[binary]

import pandas as pd
from sqlalchemy import create_engine

# Update this connection string to match your environment
engine = create_engine("postgresql+psycopg2://postgres:yourpassword@localhost:5432/ai_project")

def read_customers():
    sql = "SELECT id, name, age, email, purchase_amount FROM customers;"
    df = pd.read_sql(sql, engine)
    print('Customers:')
    print(df.head())

def write_predictions(df):
    # Example: write predictions to a table named 'predictions' (created elsewhere)
    df.to_sql('predictions', engine, if_exists='append', index=False)
    print('Wrote predictions to DB')

if __name__ == '__main__':
    read_customers()
