# Local stand-in for the book's schematic api.example.org endpoints.
# It answers only when the request contains what the printed call claims to
# send (the bearer token, the query parameters), and logs every request.
import json, sys, threading, urllib.parse
from http.server import BaseHTTPRequestHandler, HTTPServer

TOKEN = "test_token_123"
LOG = sys.argv[2] if len(sys.argv) > 2 else "mock_requests.log"


class H(BaseHTTPRequestHandler):
    def _send(self, code, obj):
        body = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        q = dict(urllib.parse.parse_qsl(u.query))
        if u.path == "/quit":  # how _runall.do stops it on Windows, which has no pkill
            self._send(200, {"quit": True})
            threading.Thread(target=self.server.shutdown, daemon=True).start()
            return
        auth = self.headers.get("Authorization", "")
        ok = False
        if u.path == "/v1/series":
            ok = auth == f"Bearer {TOKEN}" and q.get("since") == "2026-01-01"
            obj = {"data": [{"date": "2026-01-01", "value": 1.5},
                            {"date": "2026-02-01", "value": 1.7}]}
        elif u.path == "/v1/search":
            ok = q.get("q") == "heart disease" and q.get("limit") == "50"
            obj = {"results": {"items": [
                {"id": 1, "title": "Heart disease mortality", "meta": {"source": "CDC"}},
                {"id": 2, "title": "Heart disease prevalence", "meta": {"source": "BRFSS"}}]}}
        elif u.path == "/v1/echo":
            import base64
            basic = auth == "Basic " + base64.b64encode(b"user:pw").decode()
            obj = {"data": [{"bearer": int(auth == f"Bearer {TOKEN}"), "basic": int(basic),
                             "apikey_header": int(self.headers.get("X-API-Key") == "abc123"),
                             "apikey_param": int(q.get("api_key") == "abc123")}]}
            ok = True
        else:
            obj = {"error": "unknown path"}
        with open(LOG, "a") as f:
            f.write(json.dumps({"path": u.path, "query": q, "bearer_ok": auth == f"Bearer {TOKEN}",
                                "answered": ok}) + "\n")
        self._send(200 if ok else 400, obj if ok else {"error": "request did not match"})

    def do_POST(self):
        # /v1/blsquota answers the way the BLS API does once an address has
        # used its daily keyless requests: a 200 reply with no series in it.
        u = urllib.parse.urlparse(self.path)
        self.rfile.read(int(self.headers.get("Content-Length") or 0))
        ok = u.path == "/v1/blsquota"
        with open(LOG, "a") as f:
            f.write(json.dumps({"path": u.path, "method": "POST", "answered": ok}) + "\n")
        self._send(200 if ok else 400, {"status": "REQUEST_NOT_PROCESSED", "message": [
            "Request could not be serviced, as the daily threshold for total number "
            "of requests allocated to the user has been reached."], "Results": {}}
            if ok else {"error": "request did not match"})

    def log_message(self, *a):
        pass


HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
