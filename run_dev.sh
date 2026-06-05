#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
FRONTEND_DIR="$ROOT_DIR/frontend"

BACKEND_PORT="${BACKEND_PORT:-8000}"
FRONTEND_PORT="${FRONTEND_PORT:-3000}"
HOST="${HOST:-localhost}"

kill_port() {
  local port="$1"
  local pids

  pids="$(lsof -ti tcp:"$port" || true)"
  if [[ -z "$pids" ]]; then
    echo "Port $port is free."
    return 0
  fi

  echo "Killing old process(es) on port $port: $pids"
  kill $pids 2>/dev/null || true
  sleep 1

  pids="$(lsof -ti tcp:"$port" || true)"
  if [[ -n "$pids" ]]; then
    echo "Force killing process(es) on port $port: $pids"
    kill -9 $pids 2>/dev/null || true
  fi
}

ensure_backend() {
  echo "Preparing backend..."
  cd "$BACKEND_DIR"

  if [[ ! -d .venv ]]; then
    echo "Creating Python virtual environment..."
    python3 -m venv .venv
  fi

  # shellcheck disable=SC1091
  source .venv/bin/activate

  if [[ ! -f .env ]]; then
    echo "Creating backend .env from .env.example..."
    cp .env.example .env
  fi

  if ! python -c "import django" >/dev/null 2>&1 || [[ "${FORCE_INSTALL:-0}" == "1" ]]; then
    python -m pip install -r requirements.txt
  else
    echo "Backend dependencies already installed."
  fi

  python manage.py migrate
}

ensure_frontend() {
  echo "Preparing frontend..."
  cd "$FRONTEND_DIR"

  if [[ ! -f .env ]]; then
    echo "Creating frontend .env from .env.example..."
    cp .env.example .env
  fi

  if [[ ! -d node_modules || "${FORCE_INSTALL:-0}" == "1" ]]; then
    npm install
  else
    echo "Frontend dependencies already installed."
  fi
}

cleanup() {
  echo ""
  echo "Stopping dev servers..."
  if [[ -n "${BACKEND_PID:-}" ]]; then
    kill "$BACKEND_PID" 2>/dev/null || true
  fi
  if [[ -n "${FRONTEND_PID:-}" ]]; then
    kill "$FRONTEND_PID" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

echo "Project root: $ROOT_DIR"
echo "Backend port: $BACKEND_PORT"
echo "Frontend port: $FRONTEND_PORT"
echo ""

kill_port "$BACKEND_PORT"
kill_port "$FRONTEND_PORT"

ensure_backend
ensure_frontend

echo ""
echo "Starting backend..."
cd "$BACKEND_DIR"
# shellcheck disable=SC1091
source .venv/bin/activate
python manage.py runserver "$HOST:$BACKEND_PORT" &
BACKEND_PID=$!

echo "Starting frontend..."
cd "$FRONTEND_DIR"
npm run dev -- --host "$HOST" --port "$FRONTEND_PORT" &
FRONTEND_PID=$!

echo ""
echo "App is running:"
echo "  Backend:  http://$HOST:$BACKEND_PORT"
echo "  Frontend: http://$HOST:$FRONTEND_PORT"
echo ""
echo "Press Ctrl+C to stop both servers."

echo ""
wait "$BACKEND_PID" "$FRONTEND_PID"
