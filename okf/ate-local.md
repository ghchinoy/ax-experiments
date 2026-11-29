---
type: Experiment Track
title: "Track 1: Local Apple Container Substrate (ate-local)"
description: "Native macOS Local Substrate (ateapipb.ControlServer) backed by Apple container microVMs and PostgreSQL (google/ax#526)."
status: deprecated
superseded_by: /substrate-local.md
tags: [atelocal, apple-container, substrate, macos, microvm, postgres]
generated:
  by: human:ghchinoy
  at: 2026-10-31T00:00:00Z
verified:
  - by: human:ghchinoy
    at: 2026-10-31T00:00:00Z
sources:
  - id: ax-issue-526
    resource: https://github.com/google/ax/issues/526
    title: "google/ax#526: ax local start/status/stop"
  - id: ax-pr-504
    resource: https://github.com/google/ax/pull/504
    title: "google/ax#504: In-process local runtime spike (superseded by #526)"
  - id: fork-atelocal
    resource: https://github.com/ghchinoy/ax/tree/feat/ate-local-apple-container
    title: "ghchinoy/ax:feat/ate-local-apple-container"
  - id: upstream-substrate
    resource: https://github.com/agent-substrate/substrate
    title: "agent-substrate/substrate: Agent Substrate Control API (v1.0.0 since bfd5042)"
  - id: ax-pr-603
    resource: https://github.com/google/ax/pull/603
    title: "google/ax#603: Kind-based ax local and ax install (cluster.Provider)"
  - id: ax-issue-689
    resource: https://github.com/google/ax/issues/689
    title: "google/ax#689: ax local start takes 3-5 minutes on a fresh cluster"
  - id: ax-release-v040rc1
    resource: https://github.com/google/ax/releases/tag/v0.4.0-rc.1
    title: "google/ax v0.4.0-rc.1 (benchmarked ax local build)"
x-ax-experiment:
  track: ate-local
  location: in-tree
  folder: ate-local/
  beads:
    - ax-experiments-1rx
    - ax-experiments-1rx.1
    - ax-experiments-1rx.2
    - ax-experiments-1rx.3
    - ax-experiments-1rx.4
    - ax-experiments-1rx.5
    - ax-experiments-1rx.6
    - ax-experiments-1rx.7
  entrypoints:
    - ate-local/README.md
    - ate-local/PROPOSAL.md
    - ate-local/TESTING.md
    - ate-local/AX-SETUP.md
    - ate-local/HERO-DEMO-FEEDBACK.md
    - ate-local/LOCAL-BACKEND.md
    - ate-local/bench/ax-local-timing.sh
  upstream:
    repo: google/ax
    base_commit: 0b44e97
    issues: [526, 515, 517, 532, 536, 543, 563, 584, 602, 648, 689, 696]
    prs: [504, 590, 603, 618, 620, 627, 640, 688]
  forks:
    - repo: ghchinoy/ax
      branch: feat/ate-local-apple-container
    - repo: ghchinoy/ax
      branch: feat/local-backend-atelocal
---

# Track 1: Local Apple Container Substrate (`ate-local`)

## Hypothesis & Goal

Implement the **Agent Substrate Control gRPC API** (`go.ate.dev/substrate/pkg/proto/ateapipb.ControlServer` v0.6.0) backed by macOS's native **Apple `container`** runtime (`/usr/local/bin/container`), enabling the unmodified `ax` CLI and `ax-server` (with PostgreSQL 17) to provision, resume, suspend, and `ax ssh` into isolated Linux microVMs (`192.168.64.x` `vmnet` bridge) in ~3.3 seconds—without Kubernetes (`kind`), Docker Desktop, gVisor, or cloud infrastructure.[^ax-issue-526][^fork-atelocal]

## Repository Artifacts (`ate-local/`)

- `ate-local/README.md` — Track overview and quick verification commands.
- `ate-local/PROPOSAL.md` — Full architectural proposal, Substrate concept mapping, and empirical Apple Silicon benchmarks.
- `ate-local/TESTING.md` — Step-by-step verification suite (unit tests + live microVM tests + local stack walkthrough).
- `ate-local/LOCAL-BACKEND.md` — Step-by-step timing of upstream Kind-based `ax local` (v0.4.0-rc.1) vs `ate-local`, and the `local.Backend` (Option A) vs #689 Kind optimization (Option B) proposal.[^ax-issue-689]
- `ate-local/bench/ax-local-timing.sh` — Isolated, timestamped `ax local` phase harness with a pod-state monitor.
- `ate-local/archive/prior-proposal.md` & `ate-local/archive/glidepath.md` — Archived initial drafts.

## Empirical Outcomes

- **Stack Startup (`local-stack.sh up`)**: ~3.3s (`postgres:17-alpine` + `ate-local` `:50051` + `ax-server` `:8090`).
- **Actor Resume → Ready (`vmnet` IP assigned & `/readyz` 200 OK)**: 0.70s median.
- **Interactive Guest Exec (`ax ssh`)**: 0.03s over direct `vmnet` bridge IP (`192.168.64.x:80`) before the `bfd5042` rebase; currently failing (`ax-experiments-1rx.7`).
- **Kind comparison (2026-11-21, Apple M5, `ax` v0.4.0-rc.1)**: fresh `ax local start` 128–129s (one unreproduced 1059s outlier), `start` after `stop` 170–362s, vs `ate-local` warm `up` 2.7s (7.8s with a first build). On a running Kind cluster, task resume → `Working` is 0.10–0.14s vs 0.45–0.61s on `ate-local`, so the advantage is environment bring-up, not the task inner loop.[^ax-pr-603]
- **Phase B `ax local --backend=ate-local` prototype (2026-11-25, `ghchinoy/ax@d4ba29a`, `ax-experiments-1rx.6`)**: cold `ax local start --backend=ate-local` **1.77s** (~72× faster than Kind), `stop` **5.30s**, `start` after `stop` (preserving Postgres) **0.86s** (~200–420× faster than Kind), `delete` **5.43s**; zero-env-var `ax ctx` / `ax apply` / `ax resume` / `ax ssh` verified via `$AX_HOME/endpoints/<name>.json`.

## Related Experiment Tracks

- Graduated into standalone [Track 7: Substrate Local (~/projects/substrate-local)](substrate-local.md) so unmodified upstream `google/ax` binaries run against Apple `container` and rootless Podman without carrying a `google/ax` fork.
- Provides the local microVM substrate for [Track 2a: Multi-Agent Swarm Recipes (01–08)](swarm.md) and [Track 2b: Declarative Genkit Go Runner (genkit-runner)](genkit.md).
- Complements [Track 1b: Local Chromebook / Crostini Kind + Agent Substrate Stack (crostini)](crostini.md), which runs the full upstream Kind + gVisor Substrate stack on ChromeOS / Linux.
- Emits control-plane lifecycle logs consumed by [Track 3: Swarm Telemetry, Correlation IDs & Visual Replay](viz.md).

[^ax-issue-526]: google/ax#526: ax local start/status/stop
[^ax-issue-689]: google/ax#689: ax local start takes 3-5 minutes on a fresh cluster
[^ax-pr-603]: google/ax#603: Kind-based ax local and ax install (cluster.Provider)
[^fork-atelocal]: ghchinoy/ax:feat/ate-local-apple-container
