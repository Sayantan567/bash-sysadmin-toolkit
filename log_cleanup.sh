#!/bin/bash
# ============================================================
# log_cleanup.sh
# Deletes or compresses log files older than a defined number
# of days to free up disk space.
#
# Usage:
#   ./log_cleanup.sh [LOG_DIR] [DAYS] [ACTION]
#   ACTION: delete | compress (default: compress)
#   Example: ./log_cleanup.sh /var/log 30 compress
#
# Cron (runs daily at 2am):
#   0 2 * * * /opt/scripts/log_cleanup.sh /var/log 30 compress >> /var/log/log_cleanup.log 2>&1
# ============================================================

LOG_DIR=${1:-"/var/log"}
DAYS=${2:-30}
ACTION=${3:-"compress"}
DATE=$(date '+%Y-%m-%d %H:%M:%S')
HOSTNAME=$(hostname)
TOTAL_FREED=0
FILES_PROCESSED=0

echo "[$DATE] Starting log cleanup on $HOSTNAME"
echo "  Directory : $LOG_DIR"
echo "  Older than: $DAYS days"
echo "  Action    : $ACTION"
echo "--------------------------------------------------------------"

# Validate directory
if [ ! -d "$LOG_DIR" ]; then
    echo "[ERROR] Directory $LOG_DIR does not exist. Exiting."
    exit 1
fi

# Find and process old log files
while IFS= read -r FILE; do
    # Skip already compressed files
    if [[ "$FILE" == *.gz || "$FILE" == *.bz2 || "$FILE" == *.xz ]]; then
        continue
    fi

    FILE_SIZE=$(du -k "$FILE" 2>/dev/null | cut -f1)
    FILE_DATE=$(date -r "$FILE" '+%Y-%m-%d' 2>/dev/null)

    if [ "$ACTION" = "delete" ]; then
        if rm -f "$FILE" 2>/dev/null; then
            echo "[DELETED]    $FILE ($FILE_SIZE KB, dated $FILE_DATE)"
            TOTAL_FREED=$((TOTAL_FREED + FILE_SIZE))
            FILES_PROCESSED=$((FILES_PROCESSED + 1))
        else
            echo "[SKIP]       $FILE — permission denied"
        fi
    elif [ "$ACTION" = "compress" ]; then
        if gzip -f "$FILE" 2>/dev/null; then
            COMPRESSED_SIZE=$(du -k "${FILE}.gz" 2>/dev/null | cut -f1)
            SAVED=$((FILE_SIZE - COMPRESSED_SIZE))
            echo "[COMPRESSED] $FILE → ${FILE}.gz ($FILE_SIZE KB → $COMPRESSED_SIZE KB, saved $SAVED KB)"
            TOTAL_FREED=$((TOTAL_FREED + SAVED))
            FILES_PROCESSED=$((FILES_PROCESSED + 1))
        else
            echo "[SKIP]       $FILE — could not compress"
        fi
    fi
done < <(find "$LOG_DIR" -type f -name "*.log" -mtime +"$DAYS" 2>/dev/null)

echo "--------------------------------------------------------------"
echo "[$DATE] Log cleanup complete."
echo "  Files processed : $FILES_PROCESSED"
echo "  Space freed/saved: ${TOTAL_FREED} KB ($(( TOTAL_FREED / 1024 )) MB)"
