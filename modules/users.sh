#!/bin/bash

log_alert() {
    echo "[ALERT] $(date) - $1" | tee -a ./logs/alerts.log
}

# Empty password accounts
awk -F: '($2 == "") { print $1 }' /etc/shadow 2>/dev/null | while read user; do
    log_alert "User with empty password: $user"
done

# SSH root login enabled
if [ -f /etc/ssh/sshd_config ] && grep -q "^PermitRootLogin yes" /etc/ssh/sshd_config; then
    log_alert "SSH root login is enabled"
fi

# New user detection (simplified: users with UID >= 1000)
awk -F: '($3 >= 1000) { print $1 }' /etc/passwd | while read user; do
    log_alert "Potential new user: $user"
done