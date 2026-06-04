from rest_framework import serializers

from .models import Task


class TaskSerializer(serializers.ModelSerializer):
    user = serializers.PrimaryKeyRelatedField(read_only=True)

    class Meta:
        model = Task
        fields = ["id", "user", "title", "description", "status", "created_at", "updated_at"]
        read_only_fields = ["id", "user", "created_at", "updated_at"]
