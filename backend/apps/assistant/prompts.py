def build_task_context(*, tasks):
    if not tasks:
        return "The user does not have any tasks yet."

    lines = []
    for task in tasks:
        description = (task.get("description") or "").strip()
        if len(description) > 180:
            description = f"{description[:180]}..."

        description_part = f" | description: {description}" if description else ""
        lines.append(
            f"- id={task['id']} | title: {task['title']} | status: {task['status']}{description_part}"
        )

    return "\n".join(lines)


def build_task_assistant_messages(*, user, message, task_context):
    system_prompt = (
        "You are a helpful Task AI Assistant inside a CRUD task management app. "
        "Answer in the same language as the user's message when possible. "
        "Use only the task context provided below. "
        "If the user asks something unrelated to task management, politely say you can only help with their tasks. "
        "Do not invent tasks, IDs, statuses, deadlines, or private information. "
        "Keep answers concise and practical."
    )

    context_prompt = (
        f"Current user: {getattr(user, 'username', user.id)}\n\n"
        f"Recent tasks for this user:\n{task_context}"
    )

    return [
        {"role": "system", "content": system_prompt},
        {"role": "system", "content": context_prompt},
        {"role": "user", "content": message},
    ]
