<template>
  <AuthLayout>
    <RegisterForm @submit="register" />
    <p v-if="loading">Creating account...</p>
    <p v-if="error" class="error">Register failed.</p>
  </AuthLayout>
</template>

<script setup>
import AuthLayout from "@/layouts/AuthLayout.vue";
import RegisterForm from "../components/RegisterForm.vue";
import { useAuth } from "../composables/useAuth";

const { loading, error, register } = useAuth();
</script>
