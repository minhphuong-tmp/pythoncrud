import logging
import os

logger = logging.getLogger(__name__)


def is_langfuse_configured():
    return bool(os.getenv("LANGFUSE_PUBLIC_KEY") and os.getenv("LANGFUSE_SECRET_KEY"))


def normalize_usage_for_langfuse(usage):
    """Convert OpenAI/Groq token usage keys to Langfuse input/output/total keys."""
    usage = usage or {}

    input_tokens = usage.get("input") or usage.get("input_tokens") or usage.get("prompt_tokens") or 0
    output_tokens = usage.get("output") or usage.get("output_tokens") or usage.get("completion_tokens") or 0
    total_tokens = usage.get("total") or usage.get("total_tokens") or input_tokens + output_tokens

    return {
        "input": int(input_tokens or 0),
        "output": int(output_tokens or 0),
        "total": int(total_tokens or 0),
    }


def start_langfuse_trace(*, user, message, tasks, messages):
    if not is_langfuse_configured():
        return None, None

    try:
        from langfuse import Langfuse

        langfuse = Langfuse(
            public_key=os.getenv("LANGFUSE_PUBLIC_KEY"),
            secret_key=os.getenv("LANGFUSE_SECRET_KEY"),
            host=os.getenv("LANGFUSE_HOST") or os.getenv("LANGFUSE_BASE_URL", "https://cloud.langfuse.com"),
        )

        metadata = {
            "user_id": str(user.id),
            "username": getattr(user, "username", ""),
            "task_count_in_context": len(tasks),
        }

        # Langfuse SDK v2 style API.
        if hasattr(langfuse, "trace"):
            trace = langfuse.trace(
                name="task-ai-assistant",
                user_id=str(user.id),
                input=message,
                metadata=metadata,
            )
            generation = trace.generation(
                name="task-context-chat",
                model=os.getenv("OPENAI_MODEL", "gpt-4o-mini"),
                input=messages,
            )
            return langfuse, {"sdk": "v2", "trace": trace, "generation": generation}

        # Langfuse SDK v3+ style API.
        generation = langfuse.start_observation(
            name="task-context-chat",
            as_type="generation",
            input=messages,
            model=os.getenv("OPENAI_MODEL", "gpt-4o-mini"),
            metadata=metadata,
        )
        generation.set_trace_io(input=message)
        return langfuse, {"sdk": "v3", "generation": generation}
    except Exception as exc:  # Langfuse should never break the chat API.
        logger.warning("Could not start Langfuse trace: %s", exc)
        return None, None


def finish_langfuse_trace(*, langfuse, trace_data, answer=None, error=None, usage=None, model=None):
    if not langfuse or not trace_data:
        return

    try:
        generation = trace_data["generation"]
        usage_details = normalize_usage_for_langfuse(usage)

        if trace_data.get("sdk") == "v2":
            trace = trace_data["trace"]
            if error:
                generation.end(output=str(error), level="ERROR", status_message=str(error))
                trace.update(output=str(error), level="ERROR")
            else:
                generation.end(output=answer, usage=usage_details, model=model)
                trace.update(output=answer)
        else:
            if error:
                generation.update(output=str(error), level="ERROR", status_message=str(error))
                generation.set_trace_io(output=str(error))
            else:
                generation.update(output=answer, usage_details=usage_details, model=model)
                generation.set_trace_io(output=answer)
            generation.end()

        langfuse.flush()
    except Exception as exc:  # Langfuse should never break the chat API.
        logger.warning("Could not finish Langfuse trace: %s", exc)
