from rest_framework import serializers


class AssistantChatRequestSerializer(serializers.Serializer):
    message = serializers.CharField(max_length=2000, trim_whitespace=True)


class AssistantChatResponseSerializer(serializers.Serializer):
    answer = serializers.CharField()
    configured = serializers.BooleanField()
    trace_enabled = serializers.BooleanField()
