-- utilities.sql
-- Helpful functions for model versioning and prediction maintenance

-- create sequence for model versioning (optional)
CREATE SEQUENCE IF NOT EXISTS model_version_seq START 1 INCREMENT 1;

-- function to archive old predictions older than given days into predictions_archive (create archive table manually if needed)
CREATE TABLE IF NOT EXISTS predictions_archive (LIKE predictions INCLUDING ALL);

CREATE OR REPLACE FUNCTION archive_old_predictions(p_days INT) RETURNS INT AS $$
DECLARE
    moved INT;
BEGIN
    INSERT INTO predictions_archive SELECT * FROM predictions WHERE predict_ts < NOW() - (p_days || ' days')::interval;
    GET DIAGNOSTICS moved = ROW_COUNT;
    DELETE FROM predictions WHERE predict_ts < NOW() - (p_days || ' days')::interval;
    RETURN moved;
END;
$$ LANGUAGE plpgsql;
