import { httpClient } from "@/api/httpClient";

export const taskService = {
  list(params = {}) {
    return httpClient.get("/api/tasks/", { params });
  },

  create(data) {
    return httpClient.post("/api/tasks/", data);
  },

  update(id, data) {
    return httpClient.patch(`/api/tasks/${id}/`, data);
  },

  remove(id) {
    return httpClient.delete(`/api/tasks/${id}/`);
  },
};
