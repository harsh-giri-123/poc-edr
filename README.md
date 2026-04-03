# MiniEDR - Proof-of-Concept Endpoint Detection & Response

A lightweight, Bash-based Endpoint Detection & Response (EDR) system designed for small web servers and Linux systems (Ubuntu/Debian). Minimal dependencies, pure Bash implementation.

## Features

### User & Authentication Checks
- Unauthorized UID 0 users detection
- Empty password accounts
- SSH root login status
- Failed SSH login spikes
- New user detection

### Network Checks
- Suspicious listening ports
- Outbound connections to private IPs
- Reverse shell detection
- Connections to blacklisted IPs

### Process Checks
- High CPU usage processes
- Suspicious process names
- Hidden processes
- Crypto miner detection

### File Integrity Checks
- SUID/SGID files scanning
- World-writable files
- Suspicious cron jobs
- /etc/passwd modifications

### Web Server Checks
- SQL injection/XSS attempts
- Web shell detection
- Suspicious access log patterns

## Architecture

```
+---------------------+
|   Cron Scheduler    |
+----------+----------+
           |
           v
+---------------------+
|   MiniEDR Engine    |
| (Bash Script)       |
+----------+----------+
           |
   +-------+--------+
   |                |
   v                v
Logs (/var/log)   Alerts (stdout/file)
```

## Installation

1. Clone or download the repository.
2. Navigate to the `miniEDR` directory.
3. Make the script executable: `chmod +x miniEDR.sh`
4. Configure `config.conf` as needed.
5. Run manually: `./miniEDR.sh`

## Automation

Set up a cron job to run every 5 minutes:

```bash
crontab -e
```

Add the line:

```bash
*/5 * * * * /path/to/miniEDR/miniEDR.sh
```

## Configuration

Edit `config.conf` to adjust thresholds:

- `MAX_FAILED_LOGINS`: Threshold for failed SSH logins
- `MAX_CPU_USAGE`: CPU usage threshold
- `BLACKLISTED_PORTS`: Space-separated list of suspicious ports

## Logs

Alerts are logged to `logs/alerts.log` and also printed to stdout.

## Modules

The system is modular with separate scripts for different check categories:

- `modules/users.sh`: User and authentication checks
- `modules/network.sh`: Network activity checks
- `modules/processes.sh`: Process monitoring
- `modules/files.sh`: File integrity checks
- `modules/web.sh`: Web server security checks

## Web Dashboard

A simple Flask-based web dashboard is included to visualize alerts.

### Setup

1. Install dependencies:
   ```bash
   cd dashboard
   pip install -r requirements.txt
   ```

2. Run the dashboard:
   ```bash
   ./run.sh
   ```

   Or manually:
   ```bash
   source venv/bin/activate
   python app.py
   ```

3. Open http://localhost:5000 in your browser.

### Features

- **Alerts Timeline**: List of recent alerts sorted by timestamp
- **Daily Statistics**: Bar chart showing alerts per day
- **Responsive Design**: Bootstrap-based UI

## Requirements

- Bash
- Standard Linux tools: `awk`, `grep`, `find`, `ps`, `netstat` or `ss`
- Root privileges for full functionality
- Python 3 + Flask (for dashboard)

## License

MIT License

## Disclaimer

This is a proof-of-concept tool. Use at your own risk and ensure compliance with local laws and regulations.