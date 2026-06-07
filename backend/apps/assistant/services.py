from . import llm_clients, prompts, selectors, tracing


def chat_with_task_assistant(*, user, message):
    tasks = selectors.get_recent_tasks_for_context(user=user)
    task_context = prompts.build_task_context(tasks=tasks)
    messages = prompts.build_task_assistant_messages(
        user=user,
        message=message,
        task_context=task_context,
    )

    langfuse, trace_data = tracing.start_langfuse_trace(
        user=user,
        message=message,
        tasks=tasks,
        messages=messages,
    )

    try:
        llm_result = llm_clients.call_openai_chat_completion(messages=messages)
    except Exception as exc:
        tracing.finish_langfuse_trace(langfuse=langfuse, trace_data=trace_data, error=exc)
        raise

    tracing.finish_langfuse_trace(
        langfuse=langfuse,
        trace_data=trace_data,
        answer=llm_result["answer"],
        usage=llm_result.get("usage"),
        model=llm_result.get("model"),
    )

    return {
        "answer": llm_result["answer"],
        "configured": llm_result["configured"],
        "trace_enabled": bool(langfuse and trace_data),
    }
