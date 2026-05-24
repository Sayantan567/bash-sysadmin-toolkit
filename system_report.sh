#!/bin/bash
# ============================================================
# system_report.sh
# Generates a comprehensive system health report including
# CPU, memory, disk, network, top processes, and uptime.
#
# Usage:
#   ./system_report.sh [output_file]
#   Example: ./system_report.sh /tmp/report_$(date +%F).txt
#
# Cron (daily report at 7am):
#   0 7 * * * /opt/scripts/system_report.sh /var/reports/daily_$(date +\%F).txt
# ============================================================

OUTPUT=${1:-""}
HOSTNAME=$(hostname)
DATE=$(date '+%Y-%m-%d %H:%M:%S')
DIVIDER="============================================================"

report() {
    if [ -n "$OUTPUT" ]; then
        echo "$1" | tee -a "$OUTPUT"
    else
        echo "$1"
    fi
}

# Clear output file if specified
[ -n "$OUTPUT" ] && > "$OUTPUT"

report "$DIVIDER"
report "  SYSTEM HEALTH REPORT"
report "  Host : $HOSTNAME"
report "  Date : $DATE"
report "$DIVIDER"

# --- Uptime & Load ---
report ""
report "[ UPTIME & LOAD AVERAGE ]"
uptime | tee -a "$OUTPUT" 2>/dev/null || uptime

# --- CPU Usage ---
report ""
report "[ CPU USAGE (top 5 processes) ]"
ps aux --sort=-%cpu | awk 'NR==1 || NR<=6' | column -t | tee -a "$OUTPUT" 2>/dev/null \
    || ps aux --sort=-%cpu | head -6

# --- Memory Usage ---
report ""
report "[ MEMORY USAGE ]"
free -h | tee -a "$OUTPUT" 2>/dev/null || free -h
report ""
MEM_TOTAL=$(free -m | awk '/^Mem:/{print $2}')
MEM_USED=$(free -m | awk '/^Mem:/{print $3}')
MEM_PCT=$(awk "BEGIN {printf \"%.1f\", ($MEM_USED/$MEM_TOTAL)*100}")
report "  Memory used: ${MEM_USED}MB / ${MEM_TOTAL}MB (${MEM_PCT}%)"

# --- Disk Usage ---
report ""
report "[ DISK USAGE ]"
df -h --output=source,size,used,avail,pcent,target | grep -v tmpfs | grep -v devtmpfs \
    | column -t | tee -a "$OUTPUT" 2>/dev/null \
    || df -h

# --- Top Memory Processes ---
report ""
report "[ TOP 5 MEMORY-CONSUMING PROCESSES ]"
ps aux --sort=-%mem | awk 'NR==1 || NR<=6' | column -t | tee -a "$OUTPUT" 2>/dev/null \
    || ps aux --sort=-%mem | head -6

# --- Network Interfaces ---
report ""
report "[ NETWORK INTERFACES ]"
ip -brief addr show 2>/dev/null | tee -a "$OUTPUT" \
    || ifconfig 2>/dev/null | grep -E 'inet |flags' | tee -a "$OUTPUT"

# --- Failed Services ---
report ""
report "[ FAILED SYSTEMD SERVICES ]"
FAILED=$(systemctl list-units --state=failed --no-legend 2>/dev/null)
if [ -z "$FAILED" ]; then
    report "  No failed services detected."
else
    echo "$FAILED" | tee -a "$OUTPUT" 2>/dev/null
fi

# --- Last 5 System Errors ---
report ""
report "[ RECENT SYSTEM ERRORS (last 5) ]"
journalctl -p err -n 5 --no-pager 2>/dev/null | tee -a "$OUTPUT" \
    || tail -5 /var/log/messages 2>/dev/null | tee -a "$OUTPUT"

report ""
report "$DIVIDER"
report "  Report generated: $DATE"
report "$DIVIDER"

[ -n "$OUTPUT" ] && echo "" && echo "Report saved to: $OUTPUT"
