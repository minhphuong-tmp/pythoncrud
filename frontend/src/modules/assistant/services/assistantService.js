import { httpClient } from "@/api/httpClient";

export const assistantService = {
  chat(message) {
    return httpClient.post("/api/assistant/chat/", { message });
  },
};
