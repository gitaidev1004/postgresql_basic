-- core schema
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
  id BIGSERIAL PRIMARY KEY,
  name TEXT
);

CREATE TABLE IF NOT EXISTS items (
  id BIGSERIAL PRIMARY KEY,
  title TEXT,
  category TEXT
);

CREATE TABLE IF NOT EXISTS events (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id),
  item_id BIGINT REFERENCES items(id),
  event_type TEXT,
  value NUMERIC,
  created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS item_scores (
  item_id BIGINT PRIMARY KEY,
  score DOUBLE PRECISION,
  version INT,
  updated_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS predictions (
  id BIGSERIAL PRIMARY KEY,
  request_id UUID DEFAULT gen_random_uuid(),
  model_version TEXT,
  input JSONB,
  prediction NUMERIC,
  confidence NUMERIC,
  latency_ms INT,
  created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS recommendation_logs (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT,
  recs JSONB,
  created_at TIMESTAMP DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_events_user ON events(user_id, created_at);
