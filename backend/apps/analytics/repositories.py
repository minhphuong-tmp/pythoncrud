from datetime import datetime, timezone

from .clients import get_clickhouse_client


def insert_task_event(*, event_name, task_id):
    client = get_clickhouse_client()
    client.insert(
        "task_events",
        [[event_name, int(task_id), datetime.now(timezone.utc)]],
        column_names=["event_name", "task_id", "created_at"],
    )
