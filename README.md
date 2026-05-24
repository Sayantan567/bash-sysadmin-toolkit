# bash-sysadmin-toolkit

A collection of production-ready Bash scripts for Linux system administration — built from real-world experience managing large-scale RHEL/CentOS environments. These scripts automate the most common, time-consuming daily operations tasks.

---

## Scripts

| Script | Purpose |
|---|---|
| `disk_alert.sh` | Monitor disk usage and alert when threshold is exceeded |
| `service_health_check.sh` | Check critical service status and auto-restart if stopped |
| `log_cleanup.sh` | Delete or compress old log files to free disk space |
| `system_report.sh` | Generate a full system health report (CPU, memory, disk, network) |

---

## Usage

### 1. `disk_alert.sh`
Checks all mounted filesystems and alerts if usage exceeds threshold.

```bash
chmod +x disk_alert.sh

# Default (80% threshold)
./disk_alert.sh

# Custom threshold and email
./disk_alert.sh 85 admin@example.com
```

**Add to cron (runs every hour):**
```bash
0 * * * * /opt/scripts/disk_alert.sh 80 >> /var/log/disk_alert.log 2>&1
```

**Sample output:**
```
[2025-05-24 10:00:01] Running disk usage check on prod-server-01 (threshold: 80%)
--------------------------------------------------------------
[OK]    / is at 45% usage
[ALERT] /data is at 87% usage (device: /dev/sdb1)
[INFO]  Alert email sent to admin@example.com
```

---

### 2. `service_health_check.sh`
Checks services listed in `services.conf` and attempts auto-restart if any are stopped.

```bash
chmod +x service_health_check.sh

# Using default services.conf
./service_health_check.sh

# Using custom config
./service_health_check.sh /etc/myservices.conf
```

**Edit `services.conf` to define which services to monitor:**
```
sshd
crond
firewalld
nginx
```

**Add to cron (runs every 5 minutes):**
```bash
*/5 * * * * /opt/scripts/service_health_check.sh >> /var/log/service_health.log 2>&1
```

**Sample output:**
```
[2025-05-24 10:05:01] Starting service health check on prod-server-01
--------------------------------------------------------------
[OK]      sshd is running
[OK]      crond is running
[FAILED]  nginx is inactive — attempting restart...
[FIXED]   nginx restarted successfully
--------------------------------------------------------------
Total checked : 4 | Failed: 1 | Auto-restarted: 1
```

---

### 3. `log_cleanup.sh`
Finds log files older than N days and either deletes or compresses them.

```bash
chmod +x log_cleanup.sh

# Compress logs older than 30 days in /var/log
./log_cleanup.sh /var/log 30 compress

# Delete logs older than 60 days
./log_cleanup.sh /var/log 60 delete
```

**Add to cron (runs daily at 2am):**
```bash
0 2 * * * /opt/scripts/log_cleanup.sh /var/log 30 compress >> /var/log/log_cleanup.log 2>&1
```

---

### 4. `system_report.sh`
Generates a comprehensive system health snapshot.

```bash
chmod +x system_report.sh

# Print to terminal
./system_report.sh

# Save to file
./system_report.sh /tmp/report_$(date +%F).txt
```

**Add to cron (daily report at 7am):**
```bash
0 7 * * * /opt/scripts/system_report.sh /var/reports/daily_$(date +\%F).txt
```

**Report includes:**
- Uptime and load average
- Top 5 CPU-consuming processes
- Memory usage (used/total/%)
- Disk usage per filesystem
- Top 5 memory-consuming processes
- Network interface IPs
- Failed systemd services
- Recent system errors from journald

---

## Setup — Deploy to a Server

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/bash-sysadmin-toolkit.git
cd bash-sysadmin-toolkit

# Make all scripts executable
chmod +x *.sh

# Copy to a system-wide location
sudo cp *.sh /opt/scripts/
sudo cp services.conf /opt/scripts/
```

---

## Environment

Tested on:
- Red Hat Enterprise Linux 7, 8, 9
- CentOS 7, 8
- Ubuntu 20.04, 22.04

Requirements: `bash`, `systemctl`, `df`, `free`, `ps`, `journalctl` (standard on all RHEL/CentOS/Ubuntu systems)

---

## Author

**Sayantan Rakshit**  
Linux System Administrator | 2.5 years
