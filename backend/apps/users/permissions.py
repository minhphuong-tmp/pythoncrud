from rest_framework.permissions import AllowAny, IsAuthenticated


class PublicEndpoint(AllowAny):
    pass


class AuthenticatedEndpoint(IsAuthenticated):
    pass
