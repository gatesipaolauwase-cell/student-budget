# A small web server.
# It does two things:
#   1. shows index.html when you open the page
#   2. runs the budget program inside Docker when the page asks for a calculation
#
# Start it with:  python3 server.py
# Then open:      http://localhost:8000

import json
import subprocess
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

IMAGE = "budget:1.0"   # the image we built with docker build
PORT = 8000


class Handler(BaseHTTPRequestHandler):

    def do_GET(self):
        url = urlparse(self.path)

        if url.path == "/":
            self.show_page()
        elif url.path == "/calculate":
            self.calculate(parse_qs(url.query))
        else:
            self.send_error(404)

    # Send index.html to the browser
    def show_page(self):
        with open("index.html", "rb") as f:
            page = f.read()
        self.send_response(200)
        self.send_header("Content-Type", "text/html")
        self.end_headers()
        self.wfile.write(page)

    # Run: docker run --rm budget:1.0 <budget> <necessity> <necessity> ...
    def calculate(self, query):
        budget = query.get("budget", [""])[0]
        necessities = query.get("n", [])

        # The numbers go in as separate arguments (not as one shell command),
        # so nobody can sneak extra commands in.
        command = ["docker", "run", "--rm", IMAGE, budget] + necessities
        run = subprocess.run(command, capture_output=True, text=True, timeout=20)

        # Exit code 0 means it worked. Anything else means the C program
        # reported a problem (for example: necessities higher than the budget).
        if run.returncode == 0:
            answer = {"ok": True, "output": run.stdout.strip()}
        else:
            message = run.stderr.strip() or run.stdout.strip() or "Something went wrong."
            answer = {"ok": False, "output": message}

        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps(answer).encode())


server = HTTPServer(("localhost", PORT), Handler)
print("Open http://localhost:" + str(PORT))
server.serve_forever()
