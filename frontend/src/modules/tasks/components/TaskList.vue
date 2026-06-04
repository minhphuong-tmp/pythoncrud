<template>
  <ul class="task-list">
    <li v-for="task in tasks" :key="task.id" class="task-item">
      <div>
        <strong>{{ task.title }}</strong>
        <span class="badge">{{ task.status }}</span>
        <p>{{ task.description }}</p>
      </div>
      <button @click="$emit('delete', task.id)">Delete</button>
    </li>
  </ul>
</template>

<script setup>
defineProps({
  tasks: {
    type: Array,
    default: () => [],
  },
});

defineEmits(["delete"]);
</script>
