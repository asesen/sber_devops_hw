"""HTTP application with /health and a PostgreSQL visit counter."""

from __future__ import annotations

import json
import os
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import psycopg

HOST = "0.0.0.0"
PORT = int(os.environ.get("APP_PORT", "8080"))

_db_lock = threading.Lock()
_db_ready = False


def _connection():
    return psycopg.connect(
        host=os.environ.get("POSTGRES_HOST", "localhost"),
        port=int(os.environ.get("POSTGRES_PORT", "5432")),
        dbname=os.environ.get("POSTGRES_DB", "appdb"),
        user=os.environ.get("POSTGRES_USER", "app"),
        password=os.environ.get("POSTGRES_PASSWORD", ""),
        connect_timeout=3,
    )


def _ensure_schema(connection: psycopg.Connection) -> None:
    connection.execute(
        """
        CREATE TABLE IF NOT EXISTS visits (
            id integer PRIMARY KEY,
            count bigint NOT NULL
        )
        """
    )
    connection.execute(
        """
        INSERT INTO visits (id, count)
        VALUES (1, 0)
        ON CONFLICT (id) DO NOTHING
        """
    )


def _init_db() -> None:
    global _db_ready
    while True:
        try:
            with _connection() as connection:
                _ensure_schema(connection)
                connection.commit()
            with _db_lock:
                _db_ready = True
            print("database schema is ready", flush=True)
            return
        except Exception as exc:
            with _db_lock:
                _db_ready = False
            print(f"database is not ready: {type(exc).__name__}", flush=True)
            time.sleep(2)


def _increment_visits() -> int:
    with _connection() as connection:
        row = connection.execute(
            """
            UPDATE visits
            SET count = count + 1
            WHERE id = 1
            RETURNING count
            """
        ).fetchone()
        connection.commit()
    if row is None:
        raise RuntimeError("visit counter row is missing")
    return int(row[0])


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt: str, *args) -> None:
        print(f"{self.address_string()} - {fmt % args}", flush=True)

    def _write(self, status: int, payload: bytes, content_type: str) -> None:
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def do_GET(self) -> None:  # noqa: N802 - stdlib handler name
        path = self.path.split("?", 1)[0]
        if path == "/health":
            body = json.dumps({"status": "ok"}).encode("utf-8")
            self._write(200, body, "application/json; charset=utf-8")
            return
        if path == "/":
            self._write_index()
            return
        self._write(404, b"not found\n", "text/plain; charset=utf-8")

    def _write_index(self) -> None:
        with _db_lock:
            ready = _db_ready
        if not ready:
            body = _page("База данных ещё недоступна. Обновите страницу через несколько секунд.")
            self._write(503, body, "text/html; charset=utf-8")
            return
        try:
            count = _increment_visits()
        except Exception as exc:
            print(f"failed to update visit counter: {type(exc).__name__}", flush=True)
            body = _page("Не удалось записать счётчик в PostgreSQL.")
            self._write(503, body, "text/html; charset=utf-8")
            return
        body = _page(f"Счётчик визитов в PostgreSQL: <strong>{count}</strong>")
        self._write(200, body, "text/html; charset=utf-8")


def _page(message: str) -> bytes:
    html = f"""<!DOCTYPE html>
<html lang="ru">
<head>
  <meta charset="utf-8">
  <title>Lab 2</title>
  <style>
    body {{
      margin: 2rem;
      background: #ffffff;
      color: #17202a;
      font-family: "Segoe UI", sans-serif;
    }}
    a {{ color: #0b57d0; }}
  </style>
</head>
<body>
  <h1>Приложение запущено</h1>
  <p>Проверка <a href="/health">/health</a> отвечает 200.</p>
  <p>{message}</p>
</body>
</html>
"""
    return html.encode("utf-8")


def main() -> None:
    threading.Thread(target=_init_db, name="db-init", daemon=True).start()
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    print(f"listening on {HOST}:{PORT}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
