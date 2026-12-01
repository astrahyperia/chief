#!/usr/bin/env python3
"""Serve the generated dashboard page behind HTTP basic auth.

Environment:
  DASHBOARD_PASSWORD   required; the server refuses to start without it
  DASHBOARD_USER       default "chief"
  DASHBOARD_PORT       default 8787
  DASHBOARD_ROOT       default run/www

This is plain HTTP meant for a home network. The password travels unencrypted,
so do not expose the port to the internet.
"""
from __future__ import annotations

import base64
import functools
import hmac
import http.server
import os
import sys


class AuthHandler(http.server.SimpleHTTPRequestHandler):
    expected = b""

    def _authorized(self) -> bool:
        header = self.headers.get("Authorization", "")
        if not header.startswith("Basic "):
            return False
        try:
            supplied = base64.b64decode(header[6:], validate=True)
        except ValueError:
            return False
        return hmac.compare_digest(supplied, self.expected)

    def _challenge(self) -> None:
        self.send_response(401)
        self.send_header("WWW-Authenticate", 'Basic realm="Chief"')
        self.send_header("Content-Length", "0")
        self.end_headers()

    def do_GET(self):  # noqa: N802 (name set by the base class)
        if not self._authorized():
            return self._challenge()
        return super().do_GET()

    def do_HEAD(self):  # noqa: N802
        if not self._authorized():
            return self._challenge()
        return super().do_HEAD()

    def list_directory(self, path):
        self.send_error(404)
        return None

    def log_message(self, fmt, *args):  # keep container logs quiet
        return


def main() -> int:
    password = os.environ.get("DASHBOARD_PASSWORD", "")
    if not password:
        print("dashboard: DASHBOARD_PASSWORD is empty; not starting the web page", file=sys.stderr)
        return 2
    user = os.environ.get("DASHBOARD_USER", "chief")
    port = int(os.environ.get("DASHBOARD_PORT", "8787"))
    root = os.environ.get("DASHBOARD_ROOT", "run/www")
    os.makedirs(root, exist_ok=True)
    AuthHandler.expected = f"{user}:{password}".encode()
    handler = functools.partial(AuthHandler, directory=root)
    with http.server.ThreadingHTTPServer(("0.0.0.0", port), handler) as httpd:
        print(f"dashboard: serving {root} on port {port} as user '{user}'", flush=True)
        httpd.serve_forever()
    return 0


if __name__ == "__main__":
    sys.exit(main())
