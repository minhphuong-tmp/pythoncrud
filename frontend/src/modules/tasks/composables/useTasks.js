import { ref } from "vue";
import { taskService } from "../services/taskService";

export function useTasks() {
  const tasks = ref([]);
  const loading = ref(false);
  const error = ref(null);
  const currentParams = ref({});

  const normalizeListResponse = (data) => data?.results || data || [];

  const cleanParams = (params = {}) =>
    Object.fromEntries(Object.entries(params).filter(([, value]) => value !== undefined && value !== ""));

  const fetchTasks = async (params = currentParams.value) => {
    loading.value = true;
    error.value = null;
    currentParams.value = cleanParams(params);

    try {
      const response = await taskService.list(currentParams.value);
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
