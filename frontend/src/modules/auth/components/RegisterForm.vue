<template>
  <form class="auth-form" @submit.prevent="handleSubmit">
    <h1>Register</h1>
    <input v-model="form.username" placeholder="Username" autocomplete="username" required />
    <input v-model="form.email" placeholder="Email" type="email" autocomplete="email" />
    <input v-model="form.password" placeholder="Password" type="password" autocomplete="new-password" required />
    <button type="submit">Register</button>
    <p>
      Already have an account?
      <RouterLink to="/login">Login</RouterLink>
    </p>
  </form>
</template>

<script setup>
import { reactive } from "vue";

const emit = defineEmits(["submit"]);

const form = reactive({
  username: "",
  email: "",
  password: "",
});

const handleSubmit = () => {
  emit("submit", { ...form });
};
</script>
