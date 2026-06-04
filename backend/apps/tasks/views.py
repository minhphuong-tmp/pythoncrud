from rest_framework import status, viewsets
from rest_framework.response import Response

from .filters import TaskFilter
from .permissions import TaskPermission
from .serializers import TaskSerializer
from . import selectors, services


class TaskViewSet(viewsets.ModelViewSet):
    serializer_class = TaskSerializer
    permission_classes = [TaskPermission]
    filterset_class = TaskFilter

    def get_queryset(self):
        return selectors.task_list(
            user=self.request.user,
            status=self.request.query_params.get("status"),
            keyword=self.request.query_params.get("keyword"),
        )

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        task = services.create_task(user=request.user, data=serializer.validated_data)
        return Response(self.get_serializer(task).data, status=status.HTTP_201_CREATED)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop("partial", False)
        instance = self.get_object()
        serializer = self.get_serializer(instance, data=request.data, partial=partial)
        serializer.is_valid(raise_exception=True)
        task = services.update_task(task=instance, data=serializer.validated_data)
        return Response(self.get_serializer(task).data)

    def destroy(self, request, *args, **kwargs):
        instance = self.get_object()
        services.delete_task(task=instance)
        return Response(status=status.HTTP_204_NO_CONTENT)
