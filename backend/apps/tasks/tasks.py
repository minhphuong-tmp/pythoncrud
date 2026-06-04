from celery import shared_task

from apps.analytics.services import track_task_event


@shared_task
def track_task_created(task_id):
    track_task_event(event_name="task_created", task_id=task_id)


@shared_task
def track_task_updated(task_id):
    track_task_event(event_name="task_updated", task_id=task_id)


@shared_task
def track_task_deleted(task_id):
    track_task_event(event_name="task_deleted", task_id=task_id)
