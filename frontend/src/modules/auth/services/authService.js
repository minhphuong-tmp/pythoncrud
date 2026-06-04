import { httpClient } from "@/api/httpClient";

export const authService = {
  login(data) {
    return httpClient.post("/api/auth/login/", data);
  },

  register(data) {
    return httpClient.post("/api/auth/register/", data);
  },

  me() {
    return httpClient.get("/api/auth/me/");
  },
};
