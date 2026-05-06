#!/bin/bash
set -e

# === CONFIGURACIÓN ===
DB_USER="backup_user"
DB_PASSWORD="1234"
DB_NAME="mi_base"

BACKUP_DIR="$HOME/backups"
LOG_FILE="$BACKUP_DIR/backup.log"
DATE=$(date +%Y-%m-%d_%H-%M-%S)

# === CREAR CARPETA ===
mkdir -p "$BACKUP_DIR"

echo "[$DATE] Iniciando respaldo..." >> "$LOG_FILE"

# === RESPALDO ===
BACKUP_FILE="$BACKUP_DIR/$DB_NAME-$DATE.sql"

mysqldump -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" > "$BACKUP_FILE"

# === VALIDAR BACKUP ===
if [ ! -s "$BACKUP_FILE" ]; then
    echo "[$DATE] ERROR: Backup vacío" >> "$LOG_FILE"
    exit 1
fi

# === COMPRESIÓN ===
gzip "$BACKUP_FILE"

# === ELIMINAR RESPALDOS ANTIGUOS (7 días) ===
find "$BACKUP_DIR" -type f -name "*.gz" -mtime +7 -exec rm {} \;

echo "[$DATE] Respaldo completado correctamente" >> "$LOG_FILE"
