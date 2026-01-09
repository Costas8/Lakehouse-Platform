CREATE SCHEMA IF NOT EXISTS analytics;

SET search_path TO analytics;

CREATE TABLE IF NOT EXISTS user_post_metrics (
    user_id INTEGER NOT NULL,
    post_count INTEGER NOT NULL,
    computed_at TIMESTAMP NOT NULL,
    PRIMARY KEY (user_id)
);

CREATE INDEX IF NOT EXISTS idx_user_post_metrics_computed_at
    ON user_post_metrics (computed_at);

CREATE TABLE IF NOT EXISTS ingestion_audit (
    source TEXT NOT NULL,
    record_count INTEGER NOT NULL,
    ingested_at TIMESTAMP NOT NULL
);

GRANT SELECT, INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA analytics
TO lakehouse;
