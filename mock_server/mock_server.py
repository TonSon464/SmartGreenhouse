from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs
import json
import math
import threading
import time

PORT = 8000
_started = time.time()
_lock = threading.Lock()
_state = {"auto": True, "pump": False, "growLight": False, "soil": 62.0}

INDEX = """<!doctype html><html><head><meta charset="utf-8"><title>Greenhouse Mock</title>
<style>body{font-family:system-ui;background:#eef7ee;color:#17331c;padding:2rem;max-width:520px;margin:auto}
code{background:#fff;padding:.2rem .4rem;border-radius:4px}</style></head>
<body><h1>Smart Greenhouse - MOCK SERVER</h1>
<p>The Flutter app is talking to this simulated Arduino.</p>
<p>Try <code>/api/status</code> in your browser.</p>
<p>Soil dries over time; auto-mode turns the pump on below 35% and off above 55%.</p>
</body></html>"""


def _snapshot():
    t = time.time() - _started
    with _lock:
        soil = _state["soil"]
        pump = _state["pump"]
        grow = _state["growLight"]
        auto = _state["auto"]

    soil = max(8.0, soil - 0.45)
    if pump:
        soil = min(96.0, soil + 3.0)

    light_base = 55.0 + 40.0 * math.sin(t / 15.0) + (18.0 if grow else 0.0)
    with _lock:
        _state["soil"] = soil
        if auto:
            if soil < 35:
                _state["pump"] = True
            elif soil > 55:
                _state["pump"] = False
        pump = _state["pump"]
        grow = _state["growLight"]
        auto = _state["auto"]

    return {
        "ok": True,
        "online": True,
        "mode": "auto" if auto else "manual",
        "ip": "127.0.0.1 (mock)",
        "uptime": int(t),
        "sensors": {
            "soilMoisture": round(soil),
            "soilRaw": int(620 - soil * 3.2),
            "temperature": round(26.0 + 3.0 * math.sin(t / 20.0), 1),
            "humidity": round(60.0 + 8.0 * math.sin(t / 30.0 + 1), 1),
            "light": int(max(0, min(100, light_base))),
            "lightRaw": int(max(0, min(100, light_base)) * 9),
        },
        "actuators": {"pump": pump, "growLight": grow},
    }


class Handler(BaseHTTPRequestHandler):
    server_version = "GreenhouseMock/1.0"

    def _send(self, payload, status=200, ctype="application/json"):
        body = payload if isinstance(payload, str) else json.dumps(payload)
        data = body.encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", ctype)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_OPTIONS(self):
        self._send({"ok": True})

    def do_GET(self):
        parsed = urlparse(self.path)
        path = parsed.path
        query = parse_qs(parsed.query)

        if path == "/api/wifi/status":
            self._send({
                "ok": True,
                "mode": "sta",
                "needsSetup": False,
                "connected": True,
                "ssid": "MockHomeWiFi",
                "ip": "127.0.0.1",
                "apSsid": "SmartGreenhouse-Setup",
                "configured": True,
            })
        elif path == "/api/wifi/scan":
            self._send({
                "ok": True,
                "networks": [
                    {"ssid": "MockHomeWiFi", "rssi": -42},
                    {"ssid": "Greenhouse_2.4G", "rssi": -55},
                    {"ssid": "Neighbour_5G", "rssi": -70},
                ],
            })
        elif path == "/api/status":
            self._send(_snapshot())
        elif path == "/api/sensors":
            snap = _snapshot()
            self._send({"ok": True, "sensors": snap["sensors"]})
        elif path == "/api/ping":
            self._send({"ok": True, "pong": True})
        elif path in ("/api/pump", "/api/light", "/api/mode"):
            self._apply(path, query)
            self._send(_snapshot())
        elif path in ("/", "/index.html"):
            self._send(INDEX, ctype="text/html")
        else:
            self._send({"ok": False, "error": "not found"})

    def do_POST(self):
        parsed = urlparse(self.path)
        if parsed.path == "/api/wifi/config":
            self._send({"ok": True, "restarting": True})
            return
        if parsed.path != "/api/command":
            self._send({"ok": False, "error": "not found"})
            return
        length = int(self.headers.get("Content-Length", 0))
        try:
            payload = json.loads(self.rfile.read(length) or b"{}")
        except Exception:
            payload = {}
        with _lock:
            if "mode" in payload:
                _state["auto"] = payload["mode"] == "auto"
            if "pump" in payload:
                _state["auto"] = False
                _state["pump"] = bool(payload["pump"])
            if "growLight" in payload:
                _state["auto"] = False
                _state["growLight"] = bool(payload["growLight"])
        self._send(_snapshot())

    def _apply(self, path, query):
        with _lock:
            if path == "/api/pump":
                value = query.get("state", [""])[0].lower()
                if value in ("on", "1", "true"):
                    _state["auto"] = False
                    _state["pump"] = True
                elif value in ("off", "0", "false"):
                    _state["auto"] = False
                    _state["pump"] = False
            elif path == "/api/light":
                value = query.get("state", [""])[0].lower()
                if value in ("on", "1", "true"):
                    _state["auto"] = False
                    _state["growLight"] = True
                elif value in ("off", "0", "false"):
                    _state["auto"] = False
                    _state["growLight"] = False
            elif path == "/api/mode":
                value = query.get("mode", [""])[0].lower()
                if value == "auto":
                    _state["auto"] = True
                elif value == "manual":
                    _state["auto"] = False

    def log_message(self, fmt, *args):
        pass


if __name__ == "__main__":
    print("Smart Greenhouse MOCK API running at http://localhost:8000")
    print("Endpoints: /api/status  /api/sensors  /api/pump  /api/light  /api/mode")
    print("Press Ctrl+C to stop.")
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
