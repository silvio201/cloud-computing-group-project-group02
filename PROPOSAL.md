# Project Proposal: Observability Stack for Self-Hosted Applications with Prometheus & Grafana

**Course:** Cloud Computing
**Group members:** Felix Anzengruber [K12404909], Michael Doppler [K12105011], Jeanette Erlacher [K12407939]

## 1. Motivation & Goal

Modern cloud-native applications fail in ways that are invisible until users complain. Observability — collecting metrics, visualizing them, and alerting on anomalies — is therefore a core skill in operating any deployed system.

In this project we build a complete monitoring stack around a self-hosted, containerized application landscape. We deploy open-source applications (e.g., Nextcloud, Immich) together with Prometheus and Grafana using Docker Compose, instrument everything to expose metrics, define meaningful alert rules, and demonstrate live how alerts fire in a fault-injection scenario.

**Goal:** A fully reproducible repository that spins up the whole stack with `docker compose up`, collects metrics from application, container, and host level, visualizes them in Grafana dashboards, and alerts (via Alertmanager) when defined thresholds are violated.

## 2. Architecture

- **Deployment:** Docker Compose defines all services; Portainer provides a UI for managing the local Docker environment.
- **Monitored applications:** One or more self-hosted apps (Nextcloud and/or Immich), depending on metrics quality and effort.
- **Metrics sources:**
  - Application metrics (built-in `/metrics` endpoints or community exporters)
  - `node_exporter` — host metrics (CPU, RAM, disk, network)
  - `cAdvisor` — per-container metrics
- **Collection & storage:** Prometheus scrapes all targets at fixed intervals.
- **Alerting:** Prometheus alert rules evaluated by Alertmanager (routing, silencing, notifications).
- **Visualization:** Grafana dashboards fed by Prometheus datasources (overview dashboard + per-app dashboards).

## 3. Deliverables

1. `docker-compose.yml` orchestration of the full stack (documented, reproducible from scratch)
2. Instrumented applications exposing `/metrics` endpoints
3. Prometheus configuration with scrape targets and alert rules (container down, CPU saturation, memory pressure, high error/latency)
4. Alertmanager setup with notification routing
5. Grafana dashboards: system overview + application-specific views
6. **Demo scenario:** scripted fault injection (e.g., stop a container, CPU load spike, fill disk) showing alerts firing and being resolved in real time
7. Documentation: architecture diagram, setup guide, alert catalogue, lessons learned

## 4. Milestones

| # | Milestone | Description | Target |
|---|-----------|-------------|--------|
| M1 | Stack skeleton | docker-compose with apps + Prometheus + Grafana running; first metrics scraped | Week 1–2 |
| M2 | Full instrumentation | node_exporter, cAdvisor, app metrics integrated; PromQL queries validated | Week 3 |
| M3 | Dashboards | Grafana dashboards for host, containers, and applications | Week 4 |
| M4 | Alerting | Alert rules + Alertmanager routing tested with manual faults | Week 5 |
| M5 | Demo & polish | Automated fault-injection demo scenario, documentation, final presentation | Week 6 |

## 5. Responsibilities

*(Adjust names and details to the actual group members.)*

| Member | Responsibility |
|--------|----------------|
| **[Member A]** | Deployment & infrastructure: Docker Compose setup, Portainer, service networking, reproducibility |
| **[Member B]** | Metrics & collection: exporters, application instrumentation, Prometheus scrape config, PromQL |
| **[Member C]** | Visualization & alerting: Grafana dashboards, alert rules, Alertmanager, demo fault-injection scripts |

All members contribute to documentation and the final presentation. Code reviews via GitHub pull requests.

## 6. Risks & Mitigations

- **Poor metrics coverage of chosen app** → Evaluate Nextcloud vs. Immich metrics early (M1); fall back to whichever integrates better; host/container metrics always guarantee sufficient content.
- **Exporter compatibility issues** → Pin image versions; test increments in Compose rather than all at once.
- **Alert noise / flapping** → Tune thresholds and durations; validate each rule manually before the demo.
- **Time constraints** → Portainer and secondary app features are nice-to-have; core stack (metrics → dashboards → alerts → demo) is prioritized.

## 7. Demo Plan (Final Presentation)

Live walkthrough:
1. Healthy system: overview dashboard shows normal baselines.
2. Fault injection: kill a container → "instance down" alert fires; CPU stress tool → saturation alert.
3. Show alert lifecycle in Prometheus/Alertmanager UI (pending → firing → resolved) and the resulting Grafana panels.
4. Brief reflection on what the metrics revealed and operational takeaways.
