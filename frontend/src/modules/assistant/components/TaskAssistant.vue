<template>
  <section class="assistant-panel">
    <div class="assistant-header">
      <div>
        <h2>Task AI Assistant</h2>
        <p>Ask about your current tasks. Each real AI call can be traced in Langfuse.</p>
      </div>
      <button class="btn btn-clear" type="button" :disabled="loading || messages.length === 0" @click="clearMessages">
        Clear chat
      </button>
    </div>

    <div class="assistant-examples">
      <button type="button" @click="fillExample('Tôi còn task nào chưa làm?')">Unfinished tasks</button>
      <button type="button" @click="fillExample('Tóm tắt các task hiện tại cho tôi')">Summarize</button>
      <button type="button" @click="fillExample('Tôi nên ưu tiên task nào trước?')">Prioritize</button>
    </div>

    <div class="assistant-messages" aria-live="polite">
      <p v-if="messages.length === 0" class="assistant-empty">
        Try: “Tôi còn task nào chưa làm?”
      </p>

      <div
        v-for="(message, index) in messages"
        :key="index"
        class="assistant-message"
        :class="[`assistant-message-${message.role}`, { 'assistant-message-error': message.isError }]"
      >
        <strong>{{ message.role === "user" ? "You" : "AI" }}</strong>
        <p>{{ message.content }}</p>
        <small v-if="message.role === 'assistant' && !message.isError">
          AI configured: {{ message.configured ? "yes" : "no" }} · Langfuse trace: {{ message.traceEnabled ? "yes" : "no" }}
        </small>
      </div>

      <p v-if="loading" class="assistant-loading">AI is thinking...</p>
    </div>

    <form class="assistant-form" @submit.prevent="handleSubmit">
      <input v-model="draft" :disabled="loading" placeholder="Ask about your tasks..." />
      <button class="btn btn-assistant" type="submit" :disabled="loading || !draft.trim()">Send</button>
    </form>
  </section>
</template>

<script setup>
import { ref } from "vue";
import { useAssistantChat } from "../composables/useAssistantChat";

const draft = ref("");
const { messages, loading, sendMessage, clearMessages } = useAssistantChat();

const handleSubmit = async () => {
  const message = draft.value;
  draft.value = "";
  await sendMessage(message);
};

const fillExample = (message) => {
  draft.value = message;
};
</script>
