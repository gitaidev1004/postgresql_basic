from fastapi import FastAPI
from app.api import predict, recommend

app = FastAPI(title="Multimodal AI Service (Example)")

app.include_router(predict.router, prefix="/predict", tags=["Prediction"])
app.include_router(recommend.router, prefix="/recommend", tags=["Recommendation"])

@app.get("/")
def root():
    return {"status":"ok","message":"Multimodal AI Service example"}
