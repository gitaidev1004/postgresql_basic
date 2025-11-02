from fastapi import FastAPI
import pandas as pd
from sklearn.preprocessing import StandardScaler
import joblib
import psycopg
from sqlalchemy import create_engine

app = FastAPI()
engine = create_engine("postgresql+psycopg://postgres:password@localhost:5432/ai_project")
scaler = joblib.load("scaler.pkl")
model = joblib.load("rf_model.pkl")

@app.post("/predict/")
async def predict(data: dict):
    df = pd.DataFrame([data])
    X_scaled = scaler.transform(df)
    pred = model.predict(X_scaled)[0]
    prob = model.predict_proba(X_scaled)[0][1]
    # DB 저장
    conn = engine.connect()
    conn.execute(
        "INSERT INTO predictions(model_id, input_data, predicted_label, predicted_prob) VALUES (%s, %s, %s, %s)",
        (1, data, str(pred), float(prob))
    )
    conn.close()
    return {"prediction": pred, "probability": prob}
