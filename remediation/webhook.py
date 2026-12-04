import json
import subprocess
from datetime import datetime
from http.server import BaseHTTPRequestHandler, HTTPServer

ACTIONS = {
    "cloud": ["docker", "start", "cloud-app"],
    "onprem": ["ssh", "-o", "BatchMode=yes", "yazid@192.168.1.74",
               "sudo docker restart onprem-app"],
}

def log(msg):
    line = f"{datetime.now():%Y-%m-%d %H:%M:%S} {msg}"
    print(line, flush=True)
    with open("remediation.log", "a") as f:
        f.write(line + "\n")

class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        size = int(self.headers.get("Content-Length", 0))
        data = json.loads(self.rfile.read(size) or b"{}")
        for alert in data.get("alerts", []):
            job = alert["labels"].get("job")
            if alert["status"] == "firing" and job in ACTIONS:
                log(f"ALERTE {alert['labels'].get('alertname')} sur '{job}' -> remediation")
                r = subprocess.run(ACTIONS[job], capture_output=True, text=True)
                log(f"Resultat (code {r.returncode}) : {r.stdout.strip()} {r.stderr.strip()}")
        self.send_response(200)
        self.end_headers()

HTTPServer(("0.0.0.0", 9095), Handler).serve_forever()
