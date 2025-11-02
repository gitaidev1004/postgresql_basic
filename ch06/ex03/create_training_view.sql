-- create_training_view.sql
-- Create a training view joining features and labels (example)
-- Usage: psql -U postgres -d ai_project -f create_training_view.sql

CREATE OR REPLACE VIEW vw_training_data AS
SELECT f.entity_id,
       MAX(CASE WHEN f.feature_key = 'age' THEN f.feature_value END) AS age,
       MAX(CASE WHEN f.feature_key = 'income' THEN f.feature_value END) AS income,
       MAX(CASE WHEN f.feature_key = 'purchase_amount' THEN f.feature_value END) AS purchase_amount,
       l.label_value AS label
FROM features f
LEFT JOIN labels l ON f.entity_id = l.entity_id
GROUP BY f.entity_id, l.label_value;
