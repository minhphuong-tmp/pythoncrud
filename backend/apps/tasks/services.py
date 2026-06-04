from django.db import transaction

from .models import Task
from .tasks import track_task_created, track_task_deleted, track_task_updated


@transaction.atomic
def create_task(*, user, data):
    task = Task.objects.create(user=user, **data)
    track_task_created.delay(task.id)
    return task


@transaction.atomic
def update_task(*, task, data):
    for field, value in data.items():
        setattr(task, field, value)
    task.save()
    track_task_updated.delay(task.id)
    return task


@transaction.atomic
def delete_task(*, task):
    task_id = task.id
    task.delete()
    track_task_deleted.delay(task_id)
