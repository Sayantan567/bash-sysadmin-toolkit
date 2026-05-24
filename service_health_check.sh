#!/bin/bash
# ============================================================
# service_health_check.sh
# Checks the status of critical system services and restarts
# any that are found to be stopped/failed.
#
# Usage:
#   ./service_health_check.sh [config_file]
#   Default config: ./services.conf
#
# services.conf format (one service per line):
#   sshd
#   nginx
#   firewalld
#   crond
#
# Cron (runs every 5 minutes):
#   */5 * * * * /opt/scripts/service_health_check.sh >> /var/log/service_health.log 2>&1
# ============================================================

CONFIG_FILE=${1:-"$(dirname "$0")/services.conf"}
HOSTNAME=$(hostname)
DATE=$(date '+%Y-%m-%d %H:%M:%S')
FAILED_SERVICES=()
RESTARTED_SERVICES=()

# Default services to check if no config file found
DEFAULT_SERVICES=("sshd" "crond" "firewalld" "rsyslog")

echo "[$DATE] Starting service health check on $HOSTNAME"
echo "--------------------------------------------------------------"

# Load service list
if [ -f "$CONFIG_FILE" ]; then
    mapfile -t SERVICES < <(grep -v '^#' "$CONFIG_FILE" | grep -v '^$')
    echo "[INFO] Loaded $(echo "${#SERVICES[@]}") services from $CONFIG_FILE"
else
    echo "[WARN] Config file not found. Using default service list."
    SERVICES=("${DEFAULT_SERVICES[@]}")
fi

# Check each service
for SERVICE in "${SERVICES[@]}"; do
    STATUS=$(systemctl is-active "$SERVICE" 2>/dev/null)

    if [ "$STATUS" = "active" ]; then
        echo "[OK]      $SERVICE is running"
    elif [ "$STATUS" = "inactive" ] || [ "$STATUS" = "failed" ]; then
        echo "[FAILED]  $SERVICE is $STATUS — attempting restart..."
        FAILED_SERVICES+=("$SERVICE")

        # Attempt restart
        if systemctl restart "$SERVICE" 2>/dev/null; then
            sleep 2
            NEW_STATUS=$(systemctl is-active "$SERVICE" 2>/dev/null)
            if [ "$NEW_STATUS" = "active" ]; then
                echo "[FIXED]   $SERVICE restarted successfully"
                RESTARTED_SERVICES+=("$SERVICE")
            else
                echo "[ERROR]   $SERVICE restart failed — manual intervention required"
            fi
        else
            echo "[ERROR]   Could not restart $SERVICE — check permissions or service config"
        fi
    else
        echo "[UNKNOWN] $SERVICE status: $STATUS"
    fi
done

echo "--------------------------------------------------------------"
echo "[$DATE] Health check complete."
echo "  Total checked : ${#SERVICES[@]}"
echo "  Failed        : ${#FAILED_SERVICES[@]}"
echo "  Auto-restarted: ${#RESTARTED_SERVICES[@]}"

if [ ${#FAILED_SERVICES[@]} -gt 0 ]; then
    echo "  Failed list   : ${FAILED_SERVICES[*]}"
fi

