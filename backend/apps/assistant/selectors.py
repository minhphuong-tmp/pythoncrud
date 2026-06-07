from apps.tasks.models import Task


def get_recent_tasks_for_context(*, user, limit=20):
    return list(
        Task.objects.filter(user=user)
        .order_by("-created_at")
        .values("id", "title", "description", "status", "created_at", "updated_at")[:limit]
    )
