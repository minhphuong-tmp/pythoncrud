import { ref } from "vue";
import { useRouter } from "vue-router";
import { authService } from "../services/authService";
import { tokenStorage } from "@/utils/tokenStorage";

const currentUser = ref(null);

export function useAuth() {
  const router = useRouter();
  const loading = ref(false);
  const error = ref(null);

  const login = async (payload) => {
    loading.value = true;
    error.value = null;

    try {
      const response = await authService.login(payload);
      tokenStorage.setTokens(response.data);
      await fetchMe();
      await router.push("/tasks");
    } catch (err) {
      error.value = err;
    } finally {
      loading.value = false;
    }
  };

  const register = async (payload) => {
    loading.value = true;
    error.value = null;

    try {
      const response = await authService.register(payload);
      tokenStorage.setTokens(response.data.tokens);
      currentUser.value = response.data.user;
      await router.push("/tasks");
    } catch (err) {
      error.value = err;
    } finally {
      loading.value = false;
    }
  };

  const fetchMe = async () => {
    const response = await authService.me();
    currentUser.value = response.data;
    return currentUser.value;
  };

  const logout = async () => {
    tokenStorage.clearTokens();
    currentUser.value = null;
    await router.push("/login");
  };

  return { currentUser, loading, error, login, register, fetchMe, logout };
}
