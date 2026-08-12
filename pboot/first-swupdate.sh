#!/bin/sh

LOG_FILE="/home/root/sw-update.log"
SWUPDATE_BIN="/usr/bin/swupdate"
SWUPDATE_PATH="/home/root"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
    echo "$1"
}

echo "" > $LOG_FILE
#Ищем SWU файлы
SWU_FILES=$(find "$SWUPDATE_PATH" -name "*.swu" -type f)

if [ -z "$SWU_FILES" ]; then
   log "SWU файлы не найдены"
   exit 1
fi

log "Найдены SWU файлы:"
echo "$SWU_FILES" >> "$LOG_FILE"


# Выбираем самый новый файл
LATEST_SWU=$(echo "$SWU_FILES" | sort -r | head -1)
log "Выбран файл: $(basename "$LATEST_SWU")"

log "Начинаю обновление..."
log "Команда: $SWUPDATE_BIN -v -i \"$LATEST_SWU"\
#read -n 1 -s
# Запускаем обновление
if $SWUPDATE_BIN -v -i "$LATEST_SWU" 2>&1 | tee -a "$LOG_FILE"; then
   log "Обновление успешно завершено!"
    rm $LATEST_SWU
    rm -- "$0"
    sed -i '/first-swupdate.sh/d' /etc/rc.local
    sync
    sleep 3
    reboot
    exit 0
else
    log "Ошибка обновления! Проверьте лог: $LOG_FILE"
    exit 1
fi

# --------------------------------------

