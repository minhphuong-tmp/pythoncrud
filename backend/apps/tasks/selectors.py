from .models import Task


def task_list(*, user, status=None, keyword=None):
    queryset = Task.objects.filter(user=user)

    if status:
        queryset = queryset.filter(status=status)

    if keyword:
        queryset = queryset.filter(title__icontains=keyword)

    return queryset


def task_get(*, user, task_id):
    return Task.objects.get(user=user, id=task_id)
