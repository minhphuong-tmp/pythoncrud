import { ref } from "vue";
import { taskService } from "../services/taskService";

export function useTasks() {
  const tasks = ref([]);
  const loading = ref(false);
  const error = ref(null);

  const normalizeListResponse = (data) => data?.results || data || [];

  const fetchTasks = async (params = {}) => {
    loading.value = true;
    error.value = null;

    try {
      const response = await taskService.list(params);
      tasks.value = normalizeListResponse(response.data);
    } catch (err) {
      error.value = err;
    } finally {
      loading.value = false;
    }
  };

  const createTask = async (payload) => {
    await taskService.create(payload);
    await fetchTasks();
  };

  const updateTask = async (id, payload) => {
    await taskService.update(id, payload);
    await fetchTasks();
  };

  const deleteTask = async (id) => {
    await taskService.remove(id);
    await fetchTasks();
  };

  return { tasks, loading, error, fetchTasks, createTask, updateTask, deleteTask };
}
