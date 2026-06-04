import { createRouter, createWebHistory } from "vue-router";
import LoginPage from "@/modules/auth/views/LoginPage.vue";
import RegisterPage from "@/modules/auth/views/RegisterPage.vue";
import TaskPage from "@/modules/tasks/views/TaskPage.vue";
import { tokenStorage } from "@/utils/tokenStorage";

const routes = [
  { path: "/", redirect: "/tasks" },
  { path: "/login", name: "login", component: LoginPage, meta: { guestOnly: true } },
  { path: "/register", name: "register", component: RegisterPage, meta: { guestOnly: true } },
  { path: "/tasks", name: "tasks", component: TaskPage, meta: { requiresAuth: true } },
];

const router = createRouter({
  history: createWebHistory(),
  routes,
});

router.beforeEach((to) => {
  const isAuthenticated = Boolean(tokenStorage.getAccessToken());

  if (to.meta.requiresAuth && !isAuthenticated) {
    return "/login";
  }

  if (to.meta.guestOnly && isAuthenticated) {
    return "/tasks";
  }
});

export default router;
