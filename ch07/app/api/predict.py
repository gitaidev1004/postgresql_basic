from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
import pandas as pd
from app.ai.model_loader import load_model
from worker.tasks import save_prediction_async

router = APIRouter()
model = load_model("/app/models/model_v1.pkl")

class Input(BaseModel):
    feature1: float
    feature2: float

@router.post("/", response_model=dict)
def predict_endpoint(inp: Input):
    df = pd.DataFrame([inp.dict()])
    try:
        pred = model.predict(df)[0]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    try:
        save_prediction_async.delay(dict(inp), float(pred), "v1")
    except Exception:
        pass
    return {"prediction": float(pred), "model_version": "v1"}
