#!/bin/bash

USERNAME=$3
HOSTNAME=$(hostname)
DATE=$(date)

# Настройки бэкапа
BACKUP_DIR="$HOME/backups"
BACKUP_DATE=$(date +%Y-%m-%d_%H-%M-%S)

logging() {
    local MSG="[$(date +%T)] INFO: $1"
    echo "$MSG"
}

checkspace() {
    FREE_SPACE=$(df -BG / | tail -1 | awk '{print $4}' | tr -d 'G')

    if [[ $FREE_SPACE -lt 10 ]]; then
        logging "Low space on disk"
        exit 1
    fi
}

checkspace

logging "$USERNAME"
logging "RUN ON server -> $HOSTNAME start at $DATE"

RAMFREE=$(free -m | tail -2 | head -n 1 | awk '{print $4}')
RAM_THRESHOLD=$2

if [[ $RAMFREE -lt $RAM_THRESHOLD ]]; then
    logging "Error low of memory < $RAM_THRESHOLD MB"
    exit 1
fi

TARGETDIR=$1

if [[ -z $TARGETDIR ]]; then
    logging "Target dir is empty"
    exit 1
fi

if [[ ! -d $TARGETDIR ]]; then
    logging "Target dir not exists"
    exit 1
fi

logging "Work with $TARGETDIR"

for (( i=1; i<=5; i++ )); do
    logging "Iteration $i"
done

# Создание папки для бэкапов
mkdir -p "$BACKUP_DIR" || exit 1

for LOG_FILE in "$TARGETDIR"/*.log; do
    if [[ -f "$LOG_FILE" ]]; then
        logging "Work with file $LOG_FILE"

        cp "$LOG_FILE" "$BACKUP_DIR/$(basename "$LOG_FILE" .log)_$BACKUP_DATE.log" || exit 1
    fi
done
