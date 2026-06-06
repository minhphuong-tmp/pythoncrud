<template>
  <ul class="task-list">
    <li v-for="task in tasks" :key="task.id" class="task-item">
      <div>
        <strong>{{ task.title }}</strong>
        <span class="badge">{{ task.status }}</span>
        <p>{{ task.description }}</p>
      </div>
      <div class="task-actions">
        <button
          class="btn btn-done"
          type="button"
          :disabled="task.status === 'done'"
          @click="$emit('mark-done', task)"
        >
          {{ task.status === "done" ? "Done" : "Mark Done" }}
        </button>
        <button class="btn btn-delete" type="button" @click="$emit('delete', task.id)">Delete</button>
      </div>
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

defineEmits(["delete", "mark-done"]);
</script>
