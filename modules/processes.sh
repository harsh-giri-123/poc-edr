#!/bin/bash

log_alert() {
    echo "[ALERT] $(date) - $1" | tee -a ./logs/alerts.log
}

# Suspicious process names
ps aux | awk '{print $11}' | grep -E "miner|crypto|hack|exploit" | while read proc; do
    log_alert "Suspicious process name: $proc"
done

# Crypto miners detection
ps aux | grep -i miner | grep -v grep && log_alert "Possible crypto miner detected"

# Hidden processes (simplified: check for processes with PPID 1 and unusual names)
ps -eo pid,ppid,cmd | awk '$2 == 1 {print $3}' | grep -E "hidden|stealth" && log_alert "Possible hidden process detected"