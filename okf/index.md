---
okf_version: "0.3"
title: "AX Experiments Knowledge Bundle"
description: "Provenance, architecture guides, and lineage index for multi-agent swarm, local Substrate, Genkit, dgem, Antigravity, and visualization experiments against google/ax and agent-substrate/substrate."
license: Apache-2.0
---

# AX Experiments — OKF v0.3 Knowledge Bundle

## In-Tree Experiment Tracks (`ax-experiments/`)

* [Concepts: AX & Agent Substrate 1.0 Developer Mental Model](concepts.md) - Visual architecture explainers (Lustrous Graphviz) mapping Agent Substrate 1.0's 1B-actor multiplexer onto AX's settled `v0.4` programming model (`#683`, `#688`, `#692`, `#696`) and laptop-scale `ate-local` microVM swarms.
* [Track 1: Local Apple Container Substrate (ate-local)](ate-local.md) - Native macOS Local Substrate (`ateapipb.ControlServer`) backed by Apple `container` microVMs and PostgreSQL (`google/ax#526`).
* [Track 1b: Local Chromebook / Crostini Kind + Agent Substrate Stack (crostini)](crostini.md) - Empirically verified guide and bootstrap script for running AX + Agent Substrate (`v1.0.0-rc.1`) locally on a Chromebook Linux (Crostini / Bagels KVM) VM with Debian 13 (`trixie`), Kind, and gVisor sandboxes.
* [Track 2a: Multi-Agent Swarm Recipes (01–08)](swarm.md) - Eight runnable multi-agent swarm and sandbox boundary recipes (`swarm/01..08`) on Apple `container` microVMs.
* [Track 2b: Declarative Genkit Go Runner (genkit-runner)](genkit.md) - Declarative Dotprompt agents on AX with A2A JSON-RPC, Genkit HTTP, MCP, skills, and suspend/resume session snapshots (`google/ax#538`).
* [Track 2c: System-1 Decision Routing & Guardrails with dgem + Genkit on AX (dgem)](dgem.md) - Discrete-diffusion System-1 decision policies (`DiffusionGemma 26B-A4B`) + Genkit Go `v1.14.0` inside Apple `container` microVMs: `systemonex` tool-interrupt guardrails, Streamable HTTP MCP triage, and a 1-to-3 Hesitation-gated scale-to-zero specialist router swarm.
* [Track 2d: Antigravity (agy) Coding Agents on AX with Cascading dgem Safety Gates (agy)](agy.md) - Google Antigravity (`ghcr.io/rakyll/ax-images/antigravity` and `agy` CLI/Python SDK) coding tasks on AX across macOS `ate-local` and `Kind + Agent Substrate`: Phase 1 non-decision baseline and Phase 2 4-stage cascading `dgem` `PreToolUse` safety gate (`tool_safety_gate.json.tmpl`) with live `ax ssh` HITL approval.
* [Track 3: Swarm Telemetry, Correlation IDs & Visual Replay](viz.md) - JSONL trace event schema, Go recorder (`ax-trace`), Lit 3 + Force-Graph + Cytoscape CoSE replay UI, and swarm lineage RFC.
* [Track 6: End-to-End 5/5 Live AX v0.1 Hero Demo Harness (hero-demo)](hero-demo.md) - Live `5/5 🟢 PASS` execution of upstream `google/ax`'s v0.1 Hero Demo (`google/ax#590`) across `ate-local` (`google/ax#602`), warm Substrate `Tag` snapshots, digest-pinned `genkit-runner` (`v0.2.0`) multi-turn sessions across suspend/resume, stock `python:3.12-slim` runner injection, and `Apple container` → `Podman`/Kubernetes cluster promotion.

## External Companion Projects (`~/projects/*`)

* [Track 4: AX Central — Desktop Control Plane, Task Designer & Podman Shim](ax-central.md) - Standalone Wails v2 + Lit 3 + xterm.js + WebMCP desktop app (`~/projects/ax-central`) positioned as an external multi-agent orchestrator & multi-cluster workbench complementary to official `agentexecutor/studio`.
* [Track 5: AX Images — Multi-Arch Task Image Repository (ghcr.io/ghchinoy/ax-images)](ax-images.md) - Standalone multi-arch (`linux/amd64` + `linux/arm64`) task image repository (`~/projects/ax-images`, `https://github.com/ghchinoy/ax-images`) publishing `swarm-agent`, `genkit-runner`, `dgem-agent`, and `agy-agent` (`v0.3.0`) with hard-linked `/usr/local/bin/{ax-runner,ax-launcher}` and digest-pinned release manifests.
* [Track 7: Substrate Local — Standalone Zero-Kubernetes Agent Substrate v1.0.0 Daemon (~/projects/substrate-local)](substrate-local.md) - Standalone Go implementation of `go.ate.dev/substrate v1.0.0` `ControlServer` + `atenet-router` (`h2c`) over Apple `container` and rootless Podman (`https://github.com/ghchinoy/substrate-local`), allowing unmodified upstream `google/ax` binaries to run locally in ~2 seconds without fork rebases.
