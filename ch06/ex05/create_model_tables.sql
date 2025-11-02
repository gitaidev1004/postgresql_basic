CREATE TABLE IF NOT EXISTS model_meta (
    model_id SERIAL PRIMARY KEY,
    model_name TEXT NOT NULL,
    version TEXT NOT NULL,
    trained_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS model_scores (
    model_id INT REFERENCES model_meta(model_id),
    accuracy FLOAT,
    f1_score FLOAT,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY(model_id, created_at)
);

CREATE TABLE IF NOT EXISTS predictions (
    prediction_id SERIAL PRIMARY KEY,
    model_id INT REFERENCES model_meta(model_id),
    input_data JSONB,
    predicted_label TEXT,
    predicted_prob FLOAT,
    predicted_at TIMESTAMP DEFAULT NOW()
);
