#!/bin/bash

log_alert() {
    echo "[ALERT] $(date) - $1" | tee -a ./logs/alerts.log
}

# Web shell detection
find /var/www -name "*.php" -exec grep -l "eval\|system\|shell_exec" {} \; 2>/dev/null | while read file; do
    log_alert "Possible web shell: $file"
done

# Additional SQLi/XSS detection
if [ -f /var/log/apache2/access.log ]; then
    grep -E "or 1=1|script|alert\(" /var/log/apache2/access.log | tail -n 5 | while read line; do
        log_alert "Possible web attack: $line"
    done
fi

# For Nginx
if [ -f /var/log/nginx/access.log ]; then
    grep -E "union|select|<script>" /var/log/nginx/access.log | tail -n 5 | while read line; do
        log_alert "Possible web attack (Nginx): $line"
    done
fi