#!/bin/bash

# === Конфигурация ===
PROCESS_NAME="test.sh"
MONITOR_URL="https://test.com/monitoring/test/api"
LOG_FILE="/var/log/monitoring.log"
PID_FILE="/var/run/monitor_test.pid"
DEBUG=${DEBUG:-false}  # Включить через DEBUG=true ./monitor_test.sh

# === Цвета для отладки ===
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

timestamp() {
    date '+%Y-%m-%d %H:%M:%S'
}

log() {
    local level="$1"
    local message="$2"
    local line="$(timestamp) $level: $message"
    
    echo "$line" >> "$LOG_FILE"

    if [[ "$DEBUG" == "true" ]]; then
        case "$level" in
            INFO) echo -e "${GREEN}${line}${NC}" ;;
            WARNING) echo -e "${YELLOW}${line}${NC}" ;;
            ERROR) echo -e "${RED}${line}${NC}" ;;
            *) echo "$line" ;;
        esac
    fi
}

# === Основная логика ===
current_pid=$(pgrep -x "$PROCESS_NAME" || true)

if [[ -n "$current_pid" ]]; then
    # Есть процесс
    last_pid=""
    if [[ -f "$PID_FILE" ]]; then
        last_pid=$(<"$PID_FILE")
    fi

    if [[ "$last_pid" != "$current_pid" ]]; then
        log "INFO" "Process '$PROCESS_NAME' restarted. Old PID: $last_pid, New PID: $current_pid"
        echo "$current_pid" > "$PID_FILE"
    else
        log "INFO" "Process '$PROCESS_NAME' is running. PID: $current_pid"
    fi

    # Проверка доступности monitoring-сервера
    if curl --silent --fail --max-time 5 "$MONITOR_URL" > /dev/null 2>&1; then
        log "INFO" "Successfully pinged $MONITOR_URL"
    else
        log "ERROR" "Failed to reach $MONITOR_URL"
    fi

else
    log "WARNING" "Process '$PROCESS_NAME' is not running"
fi