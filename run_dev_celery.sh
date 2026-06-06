#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REDIS_HOST="${REDIS_HOST:-localhost}"
REDIS_PORT="${REDIS_PORT:-6379}"

if ! nc -z "$REDIS_HOST" "$REDIS_PORT" >/dev/null 2>&1; then
  echo "Redis is not running at $REDIS_HOST:$REDIS_PORT."
  echo "Start Celery/Redis first in another terminal:"
  echo "  ./run_celery.sh"
  exit 1
fi

export CELERY_TASK_ALWAYS_EAGER=False
export CELERY_BROKER_URL="redis://$REDIS_HOST:$REDIS_PORT/0"
export CELERY_RESULT_BACKEND="redis://$REDIS_HOST:$REDIS_PORT/1"

exec "$ROOT_DIR/run_dev.sh"
