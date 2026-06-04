<template>
  <form class="auth-form" @submit.prevent="handleSubmit">
    <h1>Login</h1>
    <input v-model="form.username" placeholder="Username" autocomplete="username" required />
    <input v-model="form.password" placeholder="Password" type="password" autocomplete="current-password" required />
    <button type="submit">Login</button>
    <p>
      No account?
      <RouterLink to="/register">Register</RouterLink>
    </p>
  </form>
</template>

<script setup>
import { reactive } from "vue";

const emit = defineEmits(["submit"]);

const form = reactive({
  username: "",
  password: "",
});

const handleSubmit = () => {
  emit("submit", { ...form });
};
</script>
