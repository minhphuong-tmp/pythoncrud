import logging

from .repositories import insert_task_event

logger = logging.getLogger(__name__)


def track_task_event(*, event_name, task_id):
    try:
        insert_task_event(event_name=event_name, task_id=task_id)
    except Exception as exc:
        # Do not break Celery worker while ClickHouse/Langfuse is not configured yet.
        logger.warning("Could not track task event: %s", exc)
