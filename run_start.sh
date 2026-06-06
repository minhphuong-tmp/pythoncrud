#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
FRONTEND_DIR="$ROOT_DIR/frontend"
LOG_DIR="$ROOT_DIR/logs"
CLICKHOUSE_DATA_DIR="${CLICKHOUSE_DATA_DIR:-$ROOT_DIR/.clickhouse}"

HOST="${HOST:-localhost}"
BACKEND_PORT="${BACKEND_PORT:-8000}"
FRONTEND_PORT="${FRONTEND_PORT:-3000}"
REDIS_PORT="${REDIS_PORT:-6379}"
CLICKHOUSE_PORT="${CLICKHOUSE_PORT:-8123}"
CLICKHOUSE_TCP_PORT="${CLICKHOUSE_TCP_PORT:-9000}"
CELERY_LOG_LEVEL="${CELERY_LOG_LEVEL:-info}"
CELERY_POOL="${CELERY_POOL:-solo}"

mkdir -p "$LOG_DIR"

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

wait_for_http() {
  local name="$1"
  local url="$2"

  echo "Waiting for $name..."
  for _ in {1..60}; do
    if curl -fsS "$url" >/dev/null 2>&1; then
      echo "$name is ready."
      return 0
    fi
    sleep 1
  done

  echo "$name is not ready. Check logs in $LOG_DIR."
  return 1
}

wait_for_redis() {
  echo "Waiting for Redis..."
  for _ in {1..30}; do
    if redis-cli -p "$REDIS_PORT" ping 2>/dev/null | grep -q PONG; then
      echo "Redis is ready."
      return 0
    fi
    sleep 1
  done

  echo "Redis is not ready. Check $LOG_DIR/redis.log."
  return 1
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

  if ! python -c "import django, celery, clickhouse_connect, redis" >/dev/null 2>&1 || [[ "${FORCE_INSTALL:-0}" == "1" ]]; then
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

start_redis() {
  if ! command -v redis-server >/dev/null 2>&1; then
    echo "redis-server is not installed. Install it with: brew install redis"
    exit 1
  fi

  echo "Starting Redis on port $REDIS_PORT..."
  redis-server --port "$REDIS_PORT" --save "" --appendonly no > "$LOG_DIR/redis.log" 2>&1 &
  REDIS_PID=$!
  wait_for_redis
}

start_clickhouse() {
  if ! command -v clickhouse >/dev/null 2>&1; then
    echo "ClickHouse is not installed. Install it with: brew install clickhouse"
    exit 1
  fi

  mkdir -p \
    "$CLICKHOUSE_DATA_DIR" \
    "$CLICKHOUSE_DATA_DIR/access" \
    "$CLICKHOUSE_DATA_DIR/preprocessed_configs" \
    "$CLICKHOUSE_DATA_DIR/tmp" \
    "$CLICKHOUSE_DATA_DIR/user_files" \
    "$CLICKHOUSE_DATA_DIR/format_schemas"

  echo "Starting ClickHouse on http://$HOST:$CLICKHOUSE_PORT..."
  (
    cd "$CLICKHOUSE_DATA_DIR"
    exec clickhouse server \
      -- \
      --path="$CLICKHOUSE_DATA_DIR/" \
      --tmp_path="$CLICKHOUSE_DATA_DIR/tmp/" \
      --user_files_path="$CLICKHOUSE_DATA_DIR/user_files/" \
      --format_schema_path="$CLICKHOUSE_DATA_DIR/format_schemas/" \
      --access_control_path="$CLICKHOUSE_DATA_DIR/access/" \
      --preprocessed_configs_dir="$CLICKHOUSE_DATA_DIR/preprocessed_configs/" \
      --http_port="$CLICKHOUSE_PORT" \
      --tcp_port="$CLICKHOUSE_TCP_PORT" \
      --listen_host="$HOST" \
      --logger.console=true
  ) > "$LOG_DIR/clickhouse.log" 2>&1 &
  CLICKHOUSE_PID=$!

  wait_for_http "ClickHouse" "http://$HOST:$CLICKHOUSE_PORT/?query=SELECT%201"

  echo "Initializing ClickHouse task_events table..."
  curl -fsS "http://$HOST:$CLICKHOUSE_PORT/" --data-binary @"$BACKEND_DIR/scripts/init_clickhouse.sql" >/dev/null
}

start_celery() {
  echo "Starting Celery worker..."
  cd "$BACKEND_DIR"
  # shellcheck disable=SC1091
  source .venv/bin/activate

  export CELERY_TASK_ALWAYS_EAGER=False
  export CELERY_BROKER_URL="redis://localhost:$REDIS_PORT/0"
  export CELERY_RESULT_BACKEND="redis://localhost:$REDIS_PORT/1"

  celery -A config worker -l "$CELERY_LOG_LEVEL" --pool="$CELERY_POOL" > "$LOG_DIR/celery.log" 2>&1 &
  CELERY_PID=$!
  sleep 3

  if ! kill -0 "$CELERY_PID" 2>/dev/null; then
    echo "Celery failed to start. Check $LOG_DIR/celery.log."
    exit 1
  fi
}

start_backend() {
  echo "Starting Django backend..."
  cd "$BACKEND_DIR"
  # shellcheck disable=SC1091
  source .venv/bin/activate

  export CELERY_TASK_ALWAYS_EAGER=False
  export CELERY_BROKER_URL="redis://localhost:$REDIS_PORT/0"
  export CELERY_RESULT_BACKEND="redis://localhost:$REDIS_PORT/1"

  python manage.py runserver "$HOST:$BACKEND_PORT" > "$LOG_DIR/backend.log" 2>&1 &
  BACKEND_PID=$!
  wait_for_http "Django backend" "http://$HOST:$BACKEND_PORT/admin/"
}

start_frontend() {
  echo "Starting Vue frontend..."
  cd "$FRONTEND_DIR"
  npm run dev -- --host "$HOST" --port "$FRONTEND_PORT" > "$LOG_DIR/frontend.log" 2>&1 &
  FRONTEND_PID=$!
  wait_for_http "Vue frontend" "http://$HOST:$FRONTEND_PORT/"
}

cleanup() {
  echo ""
  echo "Stopping full dev stack..."

  for pid in \
    "${FRONTEND_PID:-}" \
    "${BACKEND_PID:-}" \
    "${CELERY_PID:-}" \
    "${CLICKHOUSE_PID:-}" \
    "${REDIS_PID:-}"; do
    if [[ -n "$pid" ]]; then
      kill "$pid" 2>/dev/null || true
    fi
  done

  sleep 1
}

trap cleanup EXIT INT TERM

echo "Project root: $ROOT_DIR"
echo "Starting full dev stack: Redis + ClickHouse + Celery + Django + Vue"
echo ""

kill_port "$FRONTEND_PORT"
kill_port "$BACKEND_PORT"
kill_port "$REDIS_PORT"
kill_port "$CLICKHOUSE_PORT"
kill_port "$CLICKHOUSE_TCP_PORT"

ensure_backend
ensure_frontend
start_redis
start_clickhouse
start_celery
start_backend
start_frontend

echo ""
echo "Full dev stack is running:"
echo "  Frontend:   http://$HOST:$FRONTEND_PORT"
echo "  Backend:    http://$HOST:$BACKEND_PORT"
echo "  Redis:      localhost:$REDIS_PORT"
echo "  ClickHouse: http://$HOST:$CLICKHOUSE_PORT"
echo ""
echo "Login: admin / admin"
echo ""
echo "Demo flow: Create task -> Mark Done -> Delete"
echo "Then check ClickHouse events:"
echo "  curl 'http://$HOST:$CLICKHOUSE_PORT/?query=SELECT%20*%20FROM%20task_events%20ORDER%20BY%20created_at%20DESC%20LIMIT%2010'"
echo ""
echo "Logs:"
echo "  tail -f logs/celery.log"
echo "  tail -f logs/clickhouse.log"
echo "  tail -f logs/backend.log"
echo "  tail -f logs/frontend.log"
echo ""
echo "Press Ctrl+C to stop everything."

wait "$FRONTEND_PID" "$BACKEND_PID" "$CELERY_PID" "$CLICKHOUSE_PID" "$REDIS_PID"
