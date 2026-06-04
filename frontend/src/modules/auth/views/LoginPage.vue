<template>
  <AuthLayout>
    <LoginForm @submit="login" />
    <p v-if="loading">Logging in...</p>
    <p v-if="error" class="error">Login failed.</p>
  </AuthLayout>
</template>

<script setup>
import AuthLayout from "@/layouts/AuthLayout.vue";
import LoginForm from "../components/LoginForm.vue";
import { useAuth } from "../composables/useAuth";

const { loading, error, login } = useAuth();
</script>
