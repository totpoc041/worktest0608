#!/bin/bash

set -euo pipefail

BIN_DIR="/usr/local/bin"
SYSTEMD_DIR="/etc/systemd/system"
LOG_FILE="/var/log/monitoring.log"

echo "Установка скриптов..."
sudo install -m 755 monitor-test.sh "$BIN_DIR/monitor-test.sh"
sudo install -m 755 test.sh "$BIN_DIR/test.sh"

echo "Установка systemd unit-файлов..."
sudo install -m 644 monitor-test.service "$SYSTEMD_DIR/"
sudo install -m 644 monitor-test.timer "$SYSTEMD_DIR/"

echo "Обновление systemd..."
sudo systemctl daemon-reload

echo "Запуск фейкового процесса test..."
"$BIN_DIR/test.sh" &

echo "Включение таймера мониторинга..."
sudo systemctl enable --now monitor-test.timer

echo "Создание лог-файла..."
sudo touch "$LOG_FILE"
sudo chmod 644 "$LOG_FILE"

echo "Готово! Мониторинг включен, процесс 'test' работает."
