<template>
  <form class="task-filter" @submit.prevent="handleFilter">
    <input v-model="keyword" placeholder="Search by title" />
    <select v-model="status">
      <option value="">All</option>
      <option value="todo">Todo</option>
      <option value="doing">Doing</option>
      <option value="done">Done</option>
    </select>
    <button type="submit">Filter</button>
  </form>
</template>

<script setup>
import { ref } from "vue";

const emit = defineEmits(["filter"]);
const keyword = ref("");
const status = ref("");

const handleFilter = () => {
  emit("filter", {
    keyword: keyword.value || undefined,
    status: status.value || undefined,
  });
};
</script>
