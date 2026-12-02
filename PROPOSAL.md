# Project Proposal: Closed-Loop Observability & Auto-Remediation for Self-Hosted Applications with Prometheus & Grafana

**Course:** Cloud Computing  
**Group members:** Felix Anzengruber [K12404909], Michael Doppler [K12105011], Jeanette Erlacher [K12407939]

## 1. Motivation & Goal

Modern applications fail in ways that are invisible until users complain. Observability is therefore a core skill in operating any deployed system. However, standard monitoring setups stop at passive notifications—leaving human operators to manually investigate and recover from predictable failure modes (such as crashed containers, hung workers, or full temporary caches), which increases Mean Time to Recovery (MTTR).

In this project, we build a monitoring stack around a self-hosted, containerized application landscape and extend it into a **closed-loop auto-remediation pipeline**. We deploy open-source applications (e.g., Nextcloud, Immich) together with Prometheus, Alertmanager, and Grafana using Docker Compose and Portainer, instrument everything to expose metrics, and connect Alertmanager webhooks to a **custom Remediation Controller** that automatically executes recovery actions and logs them back to Grafana.

**Goal:** A fully reproducible repository that spins up the stack with Portainer, collects metrics from application, container, and host level, visualizes them in Grafana dashboards, and closes the observability loop by automatically remediating defined faults via Alertmanager webhooks—complete with safety guardrails (cooldowns/escalation) and automated Grafana annotations.

## 2. Architecture

- **Deployment:** Docker Compose defines all services; Portainer provides a UI for managing the local Docker environment.
- **Monitored applications:** One or more self-hosted apps (Nextcloud and/or Immich and/or other), depending on metrics quality and effort.
- **Metrics sources:**
  - Application metrics (built-in `/metrics` endpoints or community exporters)
  - `node_exporter` — host metrics (CPU, RAM, disk, network)
  - `cAdvisor` — per-container metrics
  - Self-instrumentation metrics exposed by the Remediation Controller (`remediation_actions_total`, success/failure counts)
- **Collection & storage:** Prometheus scrapes all targets at fixed intervals.
- **Alerting & Closed-Loop Auto-Remediation:**
  - Prometheus alert rules evaluated by Alertmanager (routing, grouping, silencing).
  - **Custom Remediation Controller:** A lightweight Python service (FastAPI + Docker Engine API) receiving Alertmanager webhook payloads. When actionable alerts fire, it executes idempotent recovery playbooks (e.g., graceful container restart, clearing temporary cache/transcoding directories on disk-pressure alerts) subject to cooldown and max-retry limits to prevent restart loops.
  - **Feedback & Escalation:** Every remediation attempt is posted back to Grafana via the HTTP Annotations API so recovery actions are visible directly on metric timelines. If remediation fails or repeats within the cooldown window, Alertmanager escalates to a human notification channel.
- **Visualization:** Grafana dashboards fed by Prometheus datasources (overview dashboard, per-app dashboards, and automated remediation audit panels).

## 3. Deliverables

- Full documentation and step-by-step setup tutorial along with reproducible `docker-compose` configurations, Prometheus rules, and Grafana dashboards.
- Source code and container image for the **Custom Auto-Remediation Controller** (webhook receiver, Docker recovery playbooks, cooldown guardrails, and Grafana annotation integration).
- Reproducible fault-injection scripts demonstrating both automated self-healing and human escalation, including an MTTR comparison between manual and automated recovery.

## 4. Milestones

| # | Milestone | Description |
|---|-----------|-------------|
| M1 | Stack skeleton | `docker-compose` + Portainer with apps + Prometheus + Grafana running; first metrics scraped |
| M2 | Full instrumentation | `node_exporter`, `cAdvisor`, app metrics integrated; PromQL queries validated |
| M3 | Dashboards & alerting | Grafana dashboards + Prometheus alert rules + Alertmanager routing configured |
| M4 | Auto-remediation loop | Custom webhook Remediation Controller implemented with Docker playbooks, cooldown guardrails, and Grafana annotations |
| M5 | Demo & polish | Automated fault-injection scenarios (self-healing + escalation), MTTR evaluation, documentation, final presentation |

## 5. Responsibilities

| Member | Responsibility |
|--------|----------------|
| **Felix Anzengruber** | Deployment & infrastructure: Docker Compose setup, Portainer, service networking, reproducibility |
| **Michael Doppler** | Metrics & collection: exporters, application instrumentation, Prometheus scrape config, PromQL, Alertmanager webhooks, Remediation Controller,|
| **Jeanette Erlacher** | Visualization, alerting & automation: Grafana dashboards, alert rules, fault-injection scripts |
| **All** | Architecture specification, demo setup, documentation, and final presentation |

All members contribute to documentation and the final presentation. Code reviews via GitHub pull requests.

## 6. Demo Plan (Final Presentation)

Live walkthrough:
1. **Healthy system:** Overview dashboard shows normal baselines across host, containers, and applications.
2. **Fault injection 1 (Closed-loop self-healing):** Kill a container or trigger disk-cache pressure → alert transitions (`pending` → `firing`) → Alertmanager triggers the Remediation Controller → service recovers automatically and a Grafana annotation marks the remediation timestamp on the timeline.
3. **Fault injection 2 (Guardrail & escalation):** Trigger repeated failures within the cooldown window → Remediation Controller halts auto-restart to prevent flapping and escalates to a critical human alert.
4. **Evaluation:** Brief comparison of measured MTTR (with vs. without auto-remediation) and operational takeaways.
