from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.db import get_db
import redis, json

router = APIRouter()
redis_client = redis.Redis(host='redis', port=6379, db=0, decode_responses=True)

@router.get("/{user_id}")
def recommend(user_id: int, n: int = 10, db: Session = Depends(get_db)):
    key = f"rec:{user_id}:{n}"
    cached = redis_client.get(key)
    if cached:
        return json.loads(cached)
    try:
        rows = list(db.execute("SELECT item_id, score FROM item_scores ORDER BY score DESC LIMIT :n", {"n": n}))
        recs = [{"item_id": r[0], "score": float(r[1])} for r in rows]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
    redis_client.set(key, json.dumps(recs), ex=60)
    return recs
