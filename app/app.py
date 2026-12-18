"""shop-status: a small web API that says whether shop.example is up, and how many orders it has."""
import json
import os
import signal
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import psycopg

PORT = int(os.environ.get("PORT", "8000"))
DATABASE_URL = os.environ.get("DATABASE_URL", "")


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            self.reply(200, {"status": "ok"})
        elif self.path == "/orders/count":
            if not DATABASE_URL:
                self.reply(503, {"error": "DATABASE_URL isn't set"})
                return
            try:
                with psycopg.connect(DATABASE_URL, connect_timeout=3) as conn:
                    count = conn.execute("select count(*) from orders").fetchone()[0]
                self.reply(200, {"orders": count})
            except psycopg.Error as e:
                self.reply(503, {"error": str(e).strip()})
        else:
            self.reply(404, {"error": "not found"})

    def reply(self, status, body):
        data = (json.dumps(body) + "\n").encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


if __name__ == "__main__":
    # docker stop sends SIGTERM. As PID 1, Python ignores it unless it's told what to do, so say: exit.
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    print(f"shop-status listening on port {PORT}", flush=True)
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
