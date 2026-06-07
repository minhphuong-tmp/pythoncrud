<template>
  <MainLayout>
    <section class="task-page">
      <div class="page-header">
        <h1>Task CRUD</h1>
        <button class="btn btn-logout" type="button" @click="logout">Logout</button>
      </div>

      <TaskFilter @filter="fetchTasks" />
      <TaskForm @submit="createTask" />

      <TaskAssistant />

      <p v-if="loading">Loading...</p>
      <p v-if="error" class="error">Could not load tasks.</p>

      <TaskList :tasks="tasks" @delete="deleteTask" @mark-done="markTaskDone" />
    </section>
  </MainLayout>
</template>

<script setup>
import { onMounted } from "vue";
import MainLayout from "@/layouts/MainLayout.vue";
import TaskFilter from "../components/TaskFilter.vue";
import TaskForm from "../components/TaskForm.vue";
import TaskList from "../components/TaskList.vue";
import TaskAssistant from "@/modules/assistant/components/TaskAssistant.vue";
import { useTasks } from "../composables/useTasks";
import { useAuth } from "@/modules/auth/composables/useAuth";

const { tasks, loading, error, fetchTasks, createTask, updateTask, deleteTask } = useTasks();
const { logout } = useAuth();

const markTaskDone = async (task) => {
  await updateTask(task.id, { status: "done" });
};

onMounted(() => fetchTasks());
</script>
