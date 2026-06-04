CREATE TABLE IF NOT EXISTS task_events (
    event_name String,
    task_id UInt64,
    created_at DateTime
)
ENGINE = MergeTree()
ORDER BY created_at;
