# CRUD Project

Django REST Framework + Vue 3 CRUD project with JWT auth, task analytics, Celery background jobs, ClickHouse event storage, and a small AI task assistant traced with Langfuse.

## Project structure

```text
backend/   Django REST Framework API
frontend/  Vue 3 + Vite app
```

## Main backend apps

```text
apps/users/      register, login, refresh token, current user
apps/tasks/      authenticated task CRUD
apps/analytics/  ClickHouse task event analytics
apps/assistant/  task AI assistant + Langfuse tracing
```

## Quick start

For local development, use the one-command starter:

```bash
./run_start.sh
```

This starts:

```text
Redis
ClickHouse
Celery worker
Django backend
Vue frontend
```

Open:

```text
http://localhost:3000
```

Login:

```text
username: admin
password: admin
```

Logs are written to:

```text
logs/
```

To stop everything, press:

```text
Ctrl + C
```

## Local prerequisites

The full stack script expects Redis and ClickHouse to be installed locally.

On macOS:

```bash
brew install redis clickhouse
```

Backend and frontend dependencies are installed automatically by `./run_start.sh` when missing.

## Environment files

Local `.env` files are ignored by Git.

Backend:

```bash
cp backend/.env.example backend/.env
```

Frontend:

```bash
cp frontend/.env.example frontend/.env
```

For real AI responses and Langfuse traces, add these to `backend/.env`:

```env
OPENAI_API_KEY=your_openai_or_openai_compatible_key
OPENAI_MODEL=gpt-4o-mini
OPENAI_BASE_URL=https://api.openai.com/v1

LANGFUSE_PUBLIC_KEY=your_langfuse_public_key
LANGFUSE_SECRET_KEY=your_langfuse_secret_key
LANGFUSE_HOST=https://cloud.langfuse.com
```

This project can also use Groq because Groq supports an OpenAI-compatible chat completions API:

```env
OPENAI_API_KEY=your_groq_key
OPENAI_MODEL=llama-3.3-70b-versatile
OPENAI_BASE_URL=https://api.groq.com/openai/v1
```

## Demo flows

### Task analytics flow

```text
Create Task -> task_created event
Mark Done   -> task_updated event
Delete      -> task_deleted event
```

Flow:

```text
Vue -> Django -> Celery delay() -> Redis -> Celery worker -> ClickHouse
```

Check ClickHouse events:

```bash
curl 'http://localhost:8123/?query=SELECT%20*%20FROM%20task_events%20ORDER%20BY%20created_at%20DESC%20LIMIT%2010'
```

### AI assistant flow

```text
Task AI Assistant -> Django assistant API -> task DB context -> OpenAI-compatible chat API -> Langfuse trace
```

Ask examples:

```text
Tôi còn task nào chưa làm?
Tóm tắt các task hiện tại cho tôi
Tôi nên ưu tiên task nào trước?
```

Traces appear in Langfuse after a successful AI call.

## Backend API

```text
POST /api/auth/register/
POST /api/auth/login/
POST /api/auth/refresh/
GET  /api/auth/me/

GET    /api/tasks/
POST   /api/tasks/
GET    /api/tasks/:id/
PATCH  /api/tasks/:id/
DELETE /api/tasks/:id/

POST   /api/assistant/chat/
```

Task and assistant APIs require JWT:

```http
Authorization: Bearer <access_token>
```

## Manual commands

Most of the time, use `./run_start.sh`. The commands below are only for debugging or running services separately.

### Run backend only

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python manage.py migrate
python manage.py runserver
```

### Run frontend only

```bash
cd frontend
npm install
cp .env.example .env
npm run dev
```

Frontend URL:

```text
http://localhost:3000
```

### Run Django + Vue without real Celery worker

```bash
./run_dev.sh
```

### Run with Celery manually

Terminal 1:

```bash
./run_celery.sh
```

Terminal 2:

```bash
./run_dev_celery.sh
```

### Run ClickHouse analytics manually

Terminal 1:

```bash
./run_clickhouse.sh
```

Terminal 2:

```bash
./run_celery.sh
```

Terminal 3:

```bash
./run_dev_celery.sh
```
