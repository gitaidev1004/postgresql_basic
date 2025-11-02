CREATE OR REPLACE FUNCTION recompute_item_popularity()
RETURNS void AS $$
BEGIN
  INSERT INTO item_scores (item_id, score, version, updated_at)
  SELECT item_id,
         SUM(CASE WHEN event_type='purchase' THEN 3 WHEN event_type='view' THEN 1 ELSE 0 END) AS s,
         COALESCE((SELECT MAX(version) FROM item_scores),0) + 1,
         now()
  FROM events
  WHERE created_at >= now() - interval '7 days'
  GROUP BY item_id
  ON CONFLICT (item_id) DO UPDATE
    SET score = EXCLUDED.score,
        version = EXCLUDED.version,
        updated_at = EXCLUDED.updated_at;
END;
$$ LANGUAGE plpgsql;
