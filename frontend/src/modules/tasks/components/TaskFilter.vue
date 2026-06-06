<template>
  <form class="task-filter" @submit.prevent="handleFilter">
    <input v-model.trim="keyword" placeholder="Search by title" />
    <select v-model="status" @change="handleFilter">
      <option value="">All statuses</option>
      <option value="todo">Todo</option>
      <option value="doing">Doing</option>
      <option value="done">Done</option>
    </select>
    <button class="btn btn-filter" type="submit">Filter</button>
    <button class="btn btn-clear" type="button" @click="handleClear">Clear</button>
  </form>
</template>

<script setup>
import { ref } from "vue";

const emit = defineEmits(["filter"]);
const keyword = ref("");
const status = ref("");

const buildParams = () => ({
  keyword: keyword.value || undefined,
  status: status.value || undefined,
});

const handleFilter = () => {
  emit("filter", buildParams());
};

const handleClear = () => {
  keyword.value = "";
  status.value = "";
  emit("filter", {});
};
</script>
