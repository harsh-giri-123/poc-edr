#!/bin/bash

log_alert() {
    echo "[ALERT] $(date) - $1" | tee -a ./logs/alerts.log
}

# Unknown outbound connections (to private IPs)
netstat -ant 2>/dev/null | grep ESTABLISHED | awk '{print $5}' | cut -d: -f1 | sort | uniq | while read ip; do
    if [[ "$ip" =~ ^10\. || "$ip" =~ ^172\. || "$ip" =~ ^192\.168\. ]]; then
        log_alert "Outbound connection to private IP: $ip"
    fi
done

# Connections to blacklisted IPs
BLACKLIST="1.1.1.1 8.8.8.8"  # Example blacklisted IPs
netstat -ant 2>/dev/null | grep ESTABLISHED | awk '{print $5}' | cut -d: -f1 | while read ip; do
    if echo "$BLACKLIST" | grep -q "$ip"; then
        log_alert "Connection to blacklisted IP: $ip"
    fi
done