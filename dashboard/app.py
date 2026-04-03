from flask import Flask, render_template
import os
from datetime import datetime
from collections import defaultdict

app = Flask(__name__)

LOG_FILE = os.path.join(os.path.dirname(__file__), '..', 'logs', 'alerts.log')

def parse_alerts():
    alerts = []
    if os.path.exists(LOG_FILE):
        with open(LOG_FILE, 'r') as f:
            for line in f:
                if line.startswith('[ALERT]'):
                    parts = line.strip().split(' - ', 2)
                    if len(parts) == 3:
                        timestamp_str = parts[0][8:]  # Remove '[ALERT] '
                        try:
                            timestamp = datetime.strptime(timestamp_str, '%a %b %d %H:%M:%S %Z %Y')
                        except ValueError:
                            timestamp = datetime.now()
                        message = parts[2]
                        alerts.append({'timestamp': timestamp, 'message': message})
    # Sort by timestamp descending
    alerts.sort(key=lambda x: x['timestamp'], reverse=True)
    return alerts

def get_alert_stats(alerts):
    stats = defaultdict(int)
    for alert in alerts:
        date = alert['timestamp'].strftime('%Y-%m-%d')
        stats[date] += 1
    return dict(stats)

@app.route('/')
def dashboard():
    alerts = parse_alerts()
    stats = get_alert_stats(alerts)
    return render_template('index.html', alerts=alerts, stats=stats)

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)