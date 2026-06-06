#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="${CLICKHOUSE_DATA_DIR:-$ROOT_DIR/.clickhouse}"
HTTP_PORT="${CLICKHOUSE_PORT:-8123}"
TCP_PORT="${CLICKHOUSE_TCP_PORT:-9000}"
HOST="${CLICKHOUSE_HOST:-localhost}"
SCHEMA_FILE="$ROOT_DIR/backend/scripts/init_clickhouse.sql"

port_is_open() {
  nc -z "$HOST" "$HTTP_PORT" >/dev/null 2>&1
}

wait_for_clickhouse() {
  echo "Waiting for ClickHouse at http://$HOST:$HTTP_PORT..."
  for _ in {1..60}; do
    if curl -fsS "http://$HOST:$HTTP_PORT/?query=SELECT%201" >/dev/null 2>&1; then
      echo "ClickHouse is ready."
      return 0
    fi
    sleep 1
  done

  echo "ClickHouse is not ready at http://$HOST:$HTTP_PORT."
  return 1
}

init_schema() {
  if [[ -f "$SCHEMA_FILE" ]]; then
    echo "Initializing ClickHouse schema from $SCHEMA_FILE..."
    curl -fsS "http://$HOST:$HTTP_PORT/" --data-binary @"$SCHEMA_FILE" >/dev/null
    echo "ClickHouse schema is ready."
  else
    echo "Schema file not found: $SCHEMA_FILE"
    exit 1
  fi
}

if ! command -v clickhouse >/dev/null 2>&1; then
  echo "ClickHouse is not installed. Install it with:"
  echo "  brew install clickhouse"
  exit 1
fi

mkdir -p \
  "$DATA_DIR" \
  "$DATA_DIR/access" \
  "$DATA_DIR/preprocessed_configs" \
  "$DATA_DIR/tmp" \
  "$DATA_DIR/user_files" \
  "$DATA_DIR/format_schemas"

if port_is_open; then
  echo "ClickHouse is already running at http://$HOST:$HTTP_PORT."
  wait_for_clickhouse
  init_schema
  echo ""
  echo "ClickHouse URL: http://$HOST:$HTTP_PORT"
  echo "Press Ctrl+C if this is the terminal you want to keep for ClickHouse logs."
  while true; do sleep 3600; done
fi

cleanup() {
  echo ""
  echo "Stopping ClickHouse..."
  if [[ -n "${CLICKHOUSE_PID:-}" ]]; then
    kill "$CLICKHOUSE_PID" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

echo "Starting ClickHouse..."
echo "  HTTP: http://$HOST:$HTTP_PORT"
echo "  TCP:  $HOST:$TCP_PORT"
echo "  Data: $DATA_DIR"
echo ""

cd "$DATA_DIR"

clickhouse server \
  -- \
  --path="$DATA_DIR/" \
  --tmp_path="$DATA_DIR/tmp/" \
  --user_files_path="$DATA_DIR/user_files/" \
  --format_schema_path="$DATA_DIR/format_schemas/" \
  --access_control_path="$DATA_DIR/access/" \
  --preprocessed_configs_dir="$DATA_DIR/preprocessed_configs/" \
  --http_port="$HTTP_PORT" \
  --tcp_port="$TCP_PORT" \
  --listen_host="$HOST" \
  --logger.console=true &
CLICKHOUSE_PID=$!

wait_for_clickhouse
init_schema

echo ""
echo "ClickHouse is running."
echo "Query examples:"
echo "  curl 'http://$HOST:$HTTP_PORT/?query=SHOW%20TABLES'"
echo "  curl 'http://$HOST:$HTTP_PORT/?query=SELECT%20*%20FROM%20task_events'"
echo ""
echo "Keep this terminal open. Press Ctrl+C to stop ClickHouse."

wait "$CLICKHOUSE_PID"
