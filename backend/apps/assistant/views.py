from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView

from .serializers import AssistantChatRequestSerializer, AssistantChatResponseSerializer
from .services import chat_with_task_assistant


class AssistantChatView(APIView):
    def post(self, request):
        serializer = AssistantChatRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        try:
            result = chat_with_task_assistant(
                user=request.user,
                message=serializer.validated_data["message"],
            )
        except RuntimeError as exc:
            return Response({"detail": str(exc)}, status=status.HTTP_502_BAD_GATEWAY)

        response_serializer = AssistantChatResponseSerializer(result)
        return Response(response_serializer.data)
