"""Tiny stdlib health server for the VK delivery worker.

Render (and any supervisor) can probe GET /healthz. The worker appends
heartbeat JSON lines to KYRON_VK_HEALTH_FILE; this server reports the age
of the newest line so a wedged worker is detectable instead of silent.

200 {"status":"ok",...} when the newest heartbeat is fresh (< 180s),
503 otherwise. No auth: it exposes only timestamps/state, never secrets.
"""
import json
import os
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HEALTH_FILE = os.environ.get('KYRON_VK_HEALTH_FILE', '/data/health.jsonl')
MAX_AGE_MS = 180_000


def latest():
    try:
        lines = Path(HEALTH_FILE).read_text().splitlines()
        for line in reversed(lines):
            if line.strip():
                return json.loads(line)
    except Exception:
        return None
    return None


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *_args):
        pass

    def do_GET(self):
        row = latest()
        now = int(time.time() * 1000)
        age = now - row['ts'] if row and isinstance(row.get('ts'), int) else None
        fresh = age is not None and age <= MAX_AGE_MS
        body = json.dumps(dict(
            status='ok' if fresh else 'stale',
            heartbeat=row, age_ms=age)).encode()
        self.send_response(200 if fresh else 503)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == '__main__':
    port = int(os.environ.get('PORT', '10000'))
    ThreadingHTTPServer(('0.0.0.0', port), Handler).serve_forever()
