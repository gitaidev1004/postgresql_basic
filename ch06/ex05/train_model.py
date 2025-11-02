import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression
import psycopg
from sqlalchemy import create_engine

# DB 연결
engine = create_engine("postgresql+psycopg://postgres:password@localhost:5432/ai_project")
conn = engine.connect()

# 데이터 읽기
df = pd.read_sql("SELECT * FROM features_labels", conn)

# 피처 / 라벨 분리
X = df.drop(columns=['label'])
y = df['label']

# 학습/검증 분할
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

# 스케일링
scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

# 모델 학습
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X_train_scaled, y_train)

# 평가
accuracy = model.score(X_test_scaled, y_test)

# 모델 정보 DB 저장
result = conn.execute(
    "INSERT INTO model_meta(model_name, version) VALUES (%s, %s) RETURNING model_id",
    ("RandomForest", "v1.0")
)
model_id = result.fetchone()[0]
conn.execute(
    "INSERT INTO model_scores(model_id, accuracy) VALUES (%s, %s)",
    (model_id, accuracy)
)

# 예측 및 DB 저장
y_pred = model.predict(X_test_scaled)
y_prob = model.predict_proba(X_test_scaled)[:,1]

for i, row in enumerate(X_test.to_dict(orient='records')):
    conn.execute(
        "INSERT INTO predictions(model_id, input_data, predicted_label, predicted_prob) VALUES (%s, %s, %s, %s)",
        (model_id, row, str(y_pred[i]), float(y_prob[i]))
    )

conn.close()
