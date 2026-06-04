# CRUD Project

Django REST Framework + Vue CRUD project.

> Git diff test: Claude edited this line on 2026-06-04.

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
http://localhost:5173
```
