#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
REDIS_HOST="${REDIS_HOST:-localhost}"
REDIS_PORT="${REDIS_PORT:-6379}"
CELERY_LOG_LEVEL="${CELERY_LOG_LEVEL:-info}"
CELERY_POOL="${CELERY_POOL:-solo}"

port_is_open() {
  nc -z "$REDIS_HOST" "$REDIS_PORT" >/dev/null 2>&1
}

wait_for_redis() {
  echo "Waiting for Redis at $REDIS_HOST:$REDIS_PORT..."
  for _ in {1..30}; do
    if port_is_open; then
      echo "Redis is ready."
      return 0
    fi
    sleep 1
  done

  echo "Redis is not ready at $REDIS_HOST:$REDIS_PORT."
  return 1
}

start_redis() {
  if port_is_open; then
    echo "Redis is already running at $REDIS_HOST:$REDIS_PORT."
    return 0
  fi

  if command -v redis-server >/dev/null 2>&1; then
    echo "Starting local redis-server on port $REDIS_PORT..."
    redis-server --daemonize yes --port "$REDIS_PORT"
    wait_for_redis
    return 0
  fi

  if command -v docker >/dev/null 2>&1; then
    echo "Starting Redis with Docker on port $REDIS_PORT..."
    docker rm -f crud-redis >/dev/null 2>&1 || true
    docker run --name crud-redis -p "$REDIS_PORT:6379" -d redis:7 >/dev/null
    wait_for_redis
    return 0
  fi

  echo "Redis is required before running Celery."
  echo "Install Redis with one of these options:"
  echo "  macOS Homebrew: brew install redis"
  echo "  Docker Desktop:  docker run --name crud-redis -p 6379:6379 -d redis:7"
  echo ""
  echo "After Redis is available, run this script again:"
  echo "  ./run_celery.sh"
  exit 1
}

ensure_backend() {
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

  if ! python -c "import celery" >/dev/null 2>&1 || [[ "${FORCE_INSTALL:-0}" == "1" ]]; then
    python -m pip install -r requirements.txt
  else
    echo "Backend dependencies already installed."
  fi
}

start_redis
ensure_backend

echo ""
echo "Starting Celery worker..."
echo "  Broker: redis://$REDIS_HOST:$REDIS_PORT/0"
echo "  Result: redis://$REDIS_HOST:$REDIS_PORT/1"
echo "  Pool:   $CELERY_POOL"
echo ""
echo "Keep this terminal open while testing Celery."
echo "In another terminal run:"
echo "  CELERY_TASK_ALWAYS_EAGER=False ./run_dev.sh"
echo ""

cd "$BACKEND_DIR"
# shellcheck disable=SC1091
source .venv/bin/activate
export CELERY_TASK_ALWAYS_EAGER=False
export CELERY_BROKER_URL="redis://$REDIS_HOST:$REDIS_PORT/0"
export CELERY_RESULT_BACKEND="redis://$REDIS_HOST:$REDIS_PORT/1"
exec celery -A config worker -l "$CELERY_LOG_LEVEL" --pool="$CELERY_POOL"
