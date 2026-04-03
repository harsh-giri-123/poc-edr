#!/bin/bash

log_alert() {
    echo "[ALERT] $(date) - $1" | tee -a ./logs/alerts.log
}

# SGID files scan
find / -perm -2000 -type f 2>/dev/null | head -n 10 | while read file; do
    log_alert "SGID file: $file"
done

# Suspicious cron jobs for all users
for user in $(cut -f1 -d: /etc/passwd); do
    crontab -u $user -l 2>/dev/null | grep -E "curl|wget|bash" && log_alert "Suspicious cron job for user $user"
done