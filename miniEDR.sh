#!/bin/bash

LOG_FILE="./logs/alerts.log"
CONFIG="./config.conf"

mkdir -p logs

log_alert() {
    echo "[ALERT] $(date) - $1" | tee -a $LOG_FILE
}

echo "Starting MiniEDR scan..."

##################################
# 1. Check UID 0 users
##################################
awk -F: '($3 == 0) { print $1 }' /etc/passwd | while read user; do
    if [[ "$user" != "root" ]]; then
        log_alert "Unauthorized UID 0 user detected: $user"
    fi
done

##################################
# 2. Failed SSH logins
##################################
FAILED=$(grep "Failed password" /var/log/auth.log 2>/dev/null | wc -l)
if [ "$FAILED" -gt 50 ]; then
    log_alert "High number of failed SSH logins: $FAILED"
fi

##################################
# 3. Suspicious open ports
##################################
ss -tuln | grep LISTEN | awk '{print $5}' | while read port; do
    if [[ "$port" =~ ":4444" || "$port" =~ ":1337" ]]; then
        log_alert "Suspicious port open: $port"
    fi
done

##################################
# 4. High CPU processes
##################################
ps aux --sort=-%cpu | awk 'NR>1 {print $2,$3,$11}' | head -n 5 | while read pid cpu cmd; do
    cpu_int=${cpu%.*}
    if [ "$cpu_int" -gt 80 ]; then
        log_alert "High CPU usage: PID=$pid CPU=$cpu CMD=$cmd"
    fi
done

##################################
# 5. SUID files scan
##################################
find / -perm -4000 -type f 2>/dev/null | while read file; do
    if [[ "$file" == *"/tmp/"* ]]; then
        log_alert "Suspicious SUID file: $file"
    fi
done

##################################
# 6. World writable files
##################################
find / -type f -perm -0002 2>/dev/null | head -n 20 | while read file; do
    log_alert "World writable file: $file"
done

##################################
# 7. Cron job persistence
##################################
crontab -l 2>/dev/null | grep -E "curl|wget|bash" && \
log_alert "Suspicious cron job detected"

##################################
# 8. Reverse shell detection
##################################
netstat -antp 2>/dev/null | grep ESTABLISHED | grep -E "bash|sh|nc" && \
log_alert "Possible reverse shell detected"

##################################
# 9. /etc/passwd modification
##################################
LAST_MOD=$(stat -c %y /etc/passwd)
echo "$LAST_MOD" > /tmp/passwd_last_check

##################################
# 10. Web attack detection (Apache)
##################################
if [ -f /var/log/apache2/access.log ]; then
    grep -E "union|select|<script>" /var/log/apache2/access.log | tail -n 5 | while read line; do
        log_alert "Possible web attack: $line"
    done
fi

echo "Scan completed."

# Load additional modules
source ./modules/users.sh
source ./modules/network.sh
source ./modules/processes.sh
source ./modules/files.sh
source ./modules/web.sh

echo "All checks completed."