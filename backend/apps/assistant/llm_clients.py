import logging
import os

logger = logging.getLogger(__name__)

OPENAI_CHAT_COMPLETIONS_PATH = "/chat/completions"


def is_llm_configured():
    return bool(os.getenv("OPENAI_API_KEY"))


def call_openai_chat_completion(*, messages):
    """Call an OpenAI-compatible chat completion API.

    The project currently uses Groq through OPENAI_BASE_URL, because Groq exposes
    an OpenAI-compatible /chat/completions endpoint.
    """
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        return {
            "answer": (
                "AI chưa được cấu hình. Hãy thêm OPENAI_API_KEY vào backend/.env, "
                "sau đó restart server để chatbot gọi model thật."
            ),
            "usage": {},
            "model": os.getenv("OPENAI_MODEL", "gpt-4o-mini"),
            "configured": False,
        }

    model = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
    base_url = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1").rstrip("/")
    url = f"{base_url}{OPENAI_CHAT_COMPLETIONS_PATH}"

    payload = {
        "model": model,
        "messages": messages,
        "temperature": float(os.getenv("OPENAI_TEMPERATURE", "0.2")),
    }

    try:
        import requests

        response = requests.post(
            url,
            headers={
                "Authorization": f"Bearer {api_key}",
                "Content-Type": "application/json",
            },
            json=payload,
            timeout=int(os.getenv("OPENAI_TIMEOUT", "30")),
        )

        if not response.ok:
            logger.warning("OpenAI-compatible API HTTP error: %s %s", response.status_code, response.text)
            raise RuntimeError(f"OpenAI-compatible API error {response.status_code}: {response.text[:500]}")

        data = response.json()
    except requests.RequestException as exc:
        logger.warning("OpenAI-compatible API connection error: %s", exc)
        raise RuntimeError(f"Could not connect to OpenAI-compatible API: {exc}") from exc

    answer = data.get("choices", [{}])[0].get("message", {}).get("content", "").strip()
    if not answer:
        answer = "Model không trả về nội dung. Hãy thử lại."

    return {
        "answer": answer,
        "usage": data.get("usage", {}),
        "model": data.get("model", model),
        "configured": True,
    }
