from worker.celery_app import celery_app
import sqlalchemy, json
from sqlalchemy import text

DATABASE_URL = "postgresql+psycopg2://svc_user:S3cureP@ss@db:5432/ai_service"
engine = sqlalchemy.create_engine(DATABASE_URL)

@celery_app.task(name="save_prediction_async")
def save_prediction_async(input_payload, prediction, model_version):
    with engine.begin() as conn:
        conn.execute(text("""INSERT INTO predictions (model_version, input, prediction, created_at)
                             VALUES (:mv, :inp, :pred, now())"""), 
                     {"mv": model_version, "inp": json.dumps(input_payload), "pred": prediction})
    return True
