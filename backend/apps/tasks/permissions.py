from rest_framework.permissions import IsAuthenticated


class TaskPermission(IsAuthenticated):
    """Only authenticated users can manage their own tasks."""
