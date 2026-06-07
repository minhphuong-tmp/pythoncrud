from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/auth/", include("apps.users.urls")),
    path("api/tasks/", include("apps.tasks.urls")),
    path("api/assistant/", include("apps.assistant.urls")),
]
