import os
from threading import Lock
from time import monotonic

import docker

from datetime import datetime
from fastapi import FastAPI
from docker.errors import APIError, NotFound
from prometheus_client import Gauge, make_asgi_app


# connect to Docker
client = docker.from_env()
# check the connection
print("Connected:", client.ping())
# list the running containers
for c in client.containers.list():
    print(f"Found: {c.name}: {c.status}")

# web app for the webhook and the Prometheus metrics
app = FastAPI()
app.mount("/metrics", make_asgi_app())
# constants
CONTAINER = {"immich_server", "nextcloud-app-1"}
STACK: dict[str, list[str]] = {
    "immich_server": ["immich_postgres", "immich_redis", "immich_machine_learning", "immich_server"],
    "nextcloud-app-1": ["nextcloud-db-1", "nextcloud-app-1"],
}
COOLDOWN_SECONDS = int(os.getenv("COOLDOWN_SECONDS", "60"))
MAX_TRIES = int(os.getenv("MAX_TRIES", "3"))
# a container has to stay healthy this long before its tries are reset
STABLE_SECONDS = int(os.getenv("STABLE_SECONDS", "300"))
WINDOW_SECONDS = 3600
# memory to save when a container was freshly started
history = {name: [] for name in STACK}
resolved_at = {}
# two alerts for the same container can arrive at the same time
lock = Lock()
# Prometheus metric that triggers the escalation mail | 0 = being handled | 1 = gave up
gave_up = Gauge("remediation_gave_up", "1 = restarting did not help", ["container"])

@app.post("/alerts")
def webhook(payload: dict):
    # read the alerts
    for alert in payload.get("alerts", []):
        labels = alert.get("labels", {})
        name = labels.get("container")
        status = alert.get("status")

        # only handle alerts that a restart can solve
        if labels.get("remediation") != "restart":
            continue
        if name not in STACK:
            log(f"Unknown container: {name}")
            continue

        with lock:
            now = monotonic()
            if status != "firing":
                # keep the history: in a crash loop the alert resolves for a short time
                resolved_at[name] = now
                gave_up.labels(name).set(0)
                continue

            since = resolved_at.pop(name, None)
            if since is not None and now - since > STABLE_SECONDS:
                log(f"{name} was stable - resetting tries")
                history[name].clear()

            # check cooldown
            history[name] = [t for t in history[name] if now - t < WINDOW_SECONDS]
            if history[name] and now - history[name][-1] < COOLDOWN_SECONDS:
                log(f"Cooldown active for {name}")
                continue

            # check retry limit
            if len(history[name]) >= MAX_TRIES:
                gave_up.labels(name).set(1)
                log(f"Giving up: {name}")
                continue
            history[name].append(now)

            for target in STACK[name]:
                try:
                    c = client.containers.get(target)
                    if c.status != "running":
                        c.start()
                        log(f"Started: {target}")
                    elif target == name:
                        c.restart()
                        log(f"Restarted: {target}")
                except NotFound:
                    log(f"Not found: {target}")
                except APIError as e:
                    log(f"Docker error for {target}: {e}")
    return {"ok": True}

def log(text):
    print(f"{datetime.now():%d.%m.%Y %H:%M:%S} {text}")

# if __name__ == "__main__":
#     import uvicorn
#     uvicorn.run(app, host="127.0.0.1", port=8001)
