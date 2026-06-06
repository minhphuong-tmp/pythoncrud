<template>
  <form class="task-form" @submit.prevent="handleSubmit">
    <input v-model="form.title" placeholder="Title" required />
    <textarea v-model="form.description" placeholder="Description" />
    <select v-model="form.status">
      <option value="todo">Todo</option>
      <option value="doing">Doing</option>
      <option value="done">Done</option>
    </select>
    <button class="btn btn-create" type="submit">Create</button>
  </form>
</template>

<script setup>
import { reactive } from "vue";

const emit = defineEmits(["submit"]);

const form = reactive({
  title: "",
  description: "",
  status: "todo",
});

const handleSubmit = () => {
  emit("submit", { ...form });
  form.title = "";
  form.description = "";
  form.status = "todo";
};
</script>
