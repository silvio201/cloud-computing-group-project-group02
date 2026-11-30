# Project Proposal: Observability Stack for Self-Hosted Applications with Prometheus & Grafana

**Course:** Cloud Computing
**Group members:** Felix Anzengruber [K12404909], Michael Doppler [K12105011], Jeanette Erlacher [K12407939]

## 1. Motivation & Goal

Modern applications fail in ways that are invisible until users complain. Observability is therefore a core skill in operating any deployed system.

In this project we build a complete monitoring stack around a self-hosted, containerized application landscape. We deploy open-source applications (e.g., Nextcloud, Immich) together with Prometheus and Grafana using Docker Compose and Portainer, instrument everything to expose metrics, define meaningful alert rules, and demonstrate live how alerts fire in a fault-injection scenario. This alerts may help in a production environment by notifying the repsonsible maintainers early and thereby reducing downtime.

**Goal:** A fully reproducible repository that spins up the whole stack with Portainer, collects metrics from application, container, and host level, visualizes them in Grafana dashboards, and alerts (via Alertmanager) when defined thresholds are violated.

## 2. Architecture

- **Deployment:** Docker Compose defines all services; Portainer provides a UI for managing the local Docker environment.
- **Monitored applications:** One or more self-hosted apps (Nextcloud and/or Immich and/or other), depending on metrics quality and effort.
- **Metrics sources:**
  - Application metrics (built-in `/metrics` endpoints or community exporters)
  - `node_exporter` — host metrics (CPU, RAM, disk, network)
  - `cAdvisor` — per-container metrics
- **Collection & storage:** Prometheus scrapes all targets at fixed intervals.
- **Alerting:** Prometheus alert rules evaluated by Alertmanager (routing, silencing, notifications).
- **Visualization:** Grafana dashboards fed by Prometheus datasources (overview dashboard + per-app dashboards).

## 3. Deliverables

We aim to deliver a full documentation on how we set up our environment with a step-by-step tutorial and providing the necessary docker-compose files.
Additionally, we want to create a reproducible demo scenario showing the alert functionality.
## 4. Milestones

| # | Milestone | Description |
|---|-----------|-------------|
| M1 | Stack skeleton | docker-compose + Portainer with apps + Prometheus + Grafana running; first metrics scraped |
| M2 | Full instrumentation | node_exporter, cAdvisor, app metrics integrated; PromQL queries validated |
| M3 | Dashboards | Grafana dashboards for host, containers, and applications |
| M4 | Alerting | Alert rules + Alertmanager routing tested with manual faults |
| M5 | Demo & polish | Automated fault-injection demo scenario, documentation, final presentation |

## 5. Responsibilities

| Member | Responsibility |
|--------|----------------|
| **Felix Anzengruber** | Deployment & infrastructure: Docker Compose setup, Portainer, service networking, reproducibility |
| **Michael Doppler** | Metrics & collection: exporters, application instrumentation, Prometheus scrape config, PromQL |
| **Jeanette Erlacher** | Visualization & alerting: Grafana dashboards, alert rules, Alertmanager, demo fault-injection scripts |
| **All** | Demo Specification and Setup

All members contribute to documentation and the final presentation. Code reviews via GitHub pull requests.

## 6. Demo Plan (Final Presentation)

Live walkthrough:
1. Healthy system: overview dashboard shows normal baselines.
2. Fault injection: kill a container → "instance down" alert fires; CPU stress tool → saturation alert.
3. Show alert lifecycle in Prometheus/Alertmanager UI (pending → firing → resolved) and the resulting Grafana panels.
4. Brief reflection on what the metrics revealed and operational takeaways.
