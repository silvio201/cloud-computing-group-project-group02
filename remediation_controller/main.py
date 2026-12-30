from time import monotonic

import docker

from datetime import datetime
## webhook
from fastapi import FastAPI
from docker.errors import APIError, NotFound
### mail
from prometheus_client import Gauge, make_asgi_app


#get the docker
client = docker.from_env()
### Test ####
#test if conncect
print("Verbunden:", client.ping())
#get names
for c in client.containers.list():
    print(f"Empfangen: {c.name}: {c.status}")

### Webhook einbinden ###
app = FastAPI()
app.mount("/metrics", make_asgi_app())
# konstanten definieren
CONTAINER = {"immich_server", "nextcloud-app-1"}
STACK: dict[str, list[str]] = {
    "immich_server": ["immich_postgres", "immich_redis", "immich_machine_learning", "immich_server"],
    "nextcloud-app-1": ["nextcloud-db-1", "nextcloud-app-1"],
}
COOLDOWN_SECONDS = 120
MAX_TRIES = 5
WINDOW_SECONDS = 3600
# memory to save wenn a container was freshly started
history = {name: [] for name in STACK}
aufgegeben = set()
#Prometheus metric to communicate to gave_up and send out an email | 0 = alert will be fixed | 1 = gaveup
gave_up = Gauge("remediation_gave_up", "1 = Neustart hat nicht geholfen", ["container"])

@app.post("/alerts")
def webhook(daten: dict):
    ## Daten auslesen ##
    for alert in daten.get("alerts", []):
        labels = alert.get("labels", {})
        name = labels.get("container")
        status = alert.get("status")

        #abfrage
        if labels.get("remediation") != "restart":
            continue
        if status != "firing":
            if name in aufgegeben:
                log(f"Alert behoben - setze Remediation für {name} zurück")
                history[name].clear()
                aufgegeben.discard(name)
            gave_up.labels(name).set(0)
            continue

        #check cooldown
        now = monotonic()
        history[name] = [t for t in history[name] if now - t < WINDOW_SECONDS]
        if history[name] and now - history[name][-1] < COOLDOWN_SECONDS:
            log(f"Cooldown aktiv für {name}")
            continue

        #check gave up
        if len(history[name]) >= MAX_TRIES:
            gave_up.labels(name).set(1)
            log(f"Gebe auf: {name}")
            aufgegeben.add(name)
            continue
        history[name].append(now)

        for target in STACK[name]:
            try:
                c = client.containers.get(target)
                if c.status != "running":
                    c.start()
                    log(f"Gestartet: {target}")
                elif target == name:
                    c.restart()
                    log(f"Neu gestartet: {target}")
            except NotFound:
                log(f"Nicht vorhanden: {target}")
            except APIError as e:
                log(f"Docker-Fehler bei {target}: {e}")
    return {"ok": True}

    #     if status == "firing" and name in CONTAINER:
    #         log(f"Empfangen: {name}: {status}")
    #         #log("FIIIRE")
    #
    #         now = monotonic()
    #         remaining = COOLDOWN_SECONDS - (now - last_restart.get(name, -COOLDOWN_SECONDS))
    #         if remaining > 0:
    #             log(f"Cooldown aktiv für {name} (noch {int(remaining)}s) – Restart übersprungen")
    #             continue
    #
    #         last_restart[name] = now
    #         targets = STACK_RESTART_ORDER.get(name, [name])
    #         for target in targets:
    #             try:
    #                 c = client.containers.get(target)
    #                 if c.status != "running":
    #                     c.start()
    #                     log(f"Gestartet: {target}")
    #                 elif target == name:
    #                     c.restart()
    #                     log(f"Neu gestartet: {target}")
    #                 else:
    #                     c.restart()
    #                     log(f"Neu gestartet: {target}")
    #             except NotFound:
    #                 log(f"Nicht vorhanden (übersprungen): {target}")
    #             except APIError as e:
    #                 log(f"Docker-API-Fehler bei {target}: {e}")
    #     else:
    #         log(f"Docker running: {name}: {status}")
    #
    # return{"ok": True}

def log(text):
    print(f"{datetime.now():%d.%m.%Y %H:%M:%S} {text}")

# if __name__ == "__main__":
#     import uvicorn
#     uvicorn.run(app, host="127.0.0.1", port=8001)
