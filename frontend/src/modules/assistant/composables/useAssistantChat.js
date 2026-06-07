import { ref } from "vue";
import { assistantService } from "../services/assistantService";

export function useAssistantChat() {
  const messages = ref([]);
  const loading = ref(false);
  const error = ref(null);

  const sendMessage = async (message) => {
    const cleanMessage = message.trim();
    if (!cleanMessage || loading.value) return;

    messages.value.push({ role: "user", content: cleanMessage });
    loading.value = true;
    error.value = null;

    try {
      const response = await assistantService.chat(cleanMessage);
      messages.value.push({
        role: "assistant",
        content: response.data.answer,
        configured: response.data.configured,
        traceEnabled: response.data.trace_enabled,
      });
    } catch (err) {
      error.value = err;
      const detail = err.response?.data?.detail || "Could not call AI assistant.";
      messages.value.push({ role: "assistant", content: detail, isError: true });
    } finally {
      loading.value = false;
    }
  };

  const clearMessages = () => {
    messages.value = [];
    error.value = null;
  };

  return { messages, loading, error, sendMessage, clearMessages };
}
