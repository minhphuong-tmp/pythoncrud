# CRUD Project

Django REST Framework + Vue CRUD project.

## Current structure

```text
backend/   Django REST Framework API
frontend/  Vue 3 + Vite app
```

## Main backend apps

```text
apps/users/      register, login, refresh token, current user
apps/tasks/      authenticated task CRUD
apps/analytics/  ClickHouse/Langfuse integration placeholder
```

## Backend quick start

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python manage.py makemigrations
python manage.py migrate
python manage.py runserver
```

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
```

Task APIs require JWT:

```http
Authorization: Bearer <access_token>
```

## Frontend quick start

```bash
cd frontend
npm install
cp .env.example .env
npm run dev
```

Open:

```text
http://localhost:3000
```

## Full local dev stack

Run everything with one command:

```bash
./run_start.sh
```

This starts Redis, ClickHouse, Celery worker, Django backend, and Vue frontend.

Open:

```text
http://localhost:3000
```

Login:

```text
username: admin
password: admin
```

Demo analytics flow:

```text
Create Task -> task_created event
Mark Done   -> task_updated event
Delete      -> task_deleted event
```

Check ClickHouse events:

```bash
curl 'http://localhost:8123/?query=SELECT%20*%20FROM%20task_events%20ORDER%20BY%20created_at%20DESC%20LIMIT%2010'
```

Logs are written to `logs/`.

## Run with Celery

For normal CRUD development without a worker, run:

```bash
./run_dev.sh
```

To test real Celery background jobs, Redis must be running.

Install Redis on macOS if needed:

```bash
brew install redis
```

Then use two terminals:

```bash
# Terminal 1: Redis + Celery worker
./run_celery.sh

# Terminal 2: Django + Vue with Celery enabled
./run_dev_celery.sh
```

Celery is used when tasks are created, updated, or deleted.

## Run with ClickHouse analytics

Install ClickHouse on macOS if needed:

```bash
brew install clickhouse
```

Then use three terminals:

```bash
# Terminal 1: ClickHouse server + task_events table
./run_clickhouse.sh

# Terminal 2: Redis + Celery worker
./run_celery.sh

# Terminal 3: Django + Vue with Celery enabled
./run_dev_celery.sh
```

Create, update, or delete a task, then check analytics events:

```bash
curl 'http://localhost:8123/?query=SELECT%20*%20FROM%20task_events%20ORDER%20BY%20created_at%20DESC%20LIMIT%2010'
```
