-- create_model_tables.sql
-- 6.2: AI 모델용 메타/피처/라벨/예측 테이블 및 뷰 생성
-- 실행: psql -U postgres -d ai_project -f create_model_tables.sql

-- features and labels (if not present already)
CREATE TABLE IF NOT EXISTS features (
    feature_id SERIAL PRIMARY KEY,
    entity_id INT NOT NULL,
    feature_key TEXT NOT NULL,
    feature_value DOUBLE PRECISION,
    ts TIMESTAMP DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_features_entity_key_ts ON features(entity_id, feature_key, ts);

CREATE TABLE IF NOT EXISTS labels (
    label_id SERIAL PRIMARY KEY,
    entity_id INT NOT NULL,
    label_key TEXT NOT NULL,
    label_value DOUBLE PRECISION,
    ts TIMESTAMP DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_labels_entity_key_ts ON labels(entity_id, label_key, ts);

-- model metadata and scores
CREATE TABLE IF NOT EXISTS model_meta (
    model_id SERIAL PRIMARY KEY,
    model_name VARCHAR(100) NOT NULL,
    algorithm VARCHAR(100),
    version VARCHAR(50),
    params JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    notes TEXT
);

CREATE TABLE IF NOT EXISTS model_scores (
    score_id SERIAL PRIMARY KEY,
    model_id INT REFERENCES model_meta(model_id),
    accuracy DOUBLE PRECISION,
    f1_score DOUBLE PRECISION,
    auc DOUBLE PRECISION,
    eval_date TIMESTAMP DEFAULT NOW()
);

-- predictions
CREATE TABLE IF NOT EXISTS predictions (
    pred_id SERIAL PRIMARY KEY,
    entity_id INT NOT NULL,
    model_id INT REFERENCES model_meta(model_id),
    predicted_value DOUBLE PRECISION,
    predicted_label BOOLEAN,
    score DOUBLE PRECISION,
    predict_ts TIMESTAMP DEFAULT NOW()
);

-- simple view joining model meta and latest score
CREATE VIEW IF NOT EXISTS vw_model_performance AS
SELECT m.model_id, m.model_name, m.algorithm, m.version, s.accuracy, s.f1_score, s.auc, s.eval_date
FROM model_meta m
LEFT JOIN (
    SELECT DISTINCT ON (model_id) model_id, accuracy, f1_score, auc, eval_date
    FROM model_scores
    ORDER BY model_id, eval_date DESC
) s ON m.model_id = s.model_id;
