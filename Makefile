SHELL := /bin/bash

# OKF v0.3 tooling:
#   binder:    https://github.com/ghchinoy/binder    (go install github.com/ghchinoy/binder@latest)
#   okf-proto: https://github.com/ghchinoy/okf-proto (go install github.com/ghchinoy/okf-proto/cmd/okf-proto@latest)
#   validate.py (optional): ../open-knowledge-format/skills/okf-generate/scripts/validate.py
BINDER ?= $(shell command -v binder 2>/dev/null || echo $(HOME)/go/bin/binder)
OKF_PROTO ?= $(shell command -v okf-proto 2>/dev/null || echo $(HOME)/go/bin/okf-proto)
OKF_VALIDATE_PY ?= $(wildcard ../open-knowledge-format/skills/okf-generate/scripts/validate.py)
AX_REPO ?= $(HOME)/projects/ax
AX_IMAGES_REPO ?= $(HOME)/projects/ax-images
AX_CENTRAL_REPO ?= $(HOME)/projects/ax-central
SUBSTRATE_LOCAL_REPO ?= $(HOME)/projects/substrate-local
RC_VERSION ?=

.PHONY: help check okf-validate rc-static rc-quick rc-full rc-bench stack-up stack-status stack-down agent-image ax-images-local build-recorder viz-install viz-build viz-dev viz-preview genkit-apple hero-demo dgem-up dgem-status dgem-down dgem-cloudrun-down dgem-01 dgem-02 dgem-03 agy-01 agy-02 swarm-01 swarm-02 swarm-03 swarm-04 swarm-05 swarm-06 swarm-07 swarm-08

help:
	@echo "Targets:"
	@echo "  make stack-up         Start local AX + ate-local stack (in $(AX_REPO))"
	@echo "  make stack-status     Show status of local AX + ate-local stack"
	@echo "  make stack-down       Stop local AX + ate-local stack"
	@echo "  make check            Run all static verification gates (OKF v0.3, shell lint, Go recorder)"
	@echo "  make rc-static        Tier 0 RC gate: static & unit checks across all 4 repos (~30s)"
	@echo "  make rc-quick         Tier 1 RC gate: static + live zero-LLM smoke + scorecard (~60s)"
	@echo "  make rc-full          Tier 2 RC gate: full sweep including LLM, Hero Demo, dgem & agy (~3-6m)"
	@echo "  make rc-bench         Tier 3 RC gate: quick + Kind timing benchmark (~15m)"
	@echo "  make okf-validate     Validate OKF v0.3 bundle with binder and okf-proto"
	@echo "  make agent-image      Build ax-agent-local:latest in Apple container"
	@echo "  make ax-images-local  Build ghcr.io/ghchinoy/ax-images/* in Apple container (via $(AX_IMAGES_REPO))"
	@echo "  make genkit-apple     Run Genkit Go runner (#538) E2E in Apple container microVM"
	@echo "  make hero-demo        Run End-to-End 5/5 Live AX v0.1 Hero Demo (#590/#602) across Apple container & Podman"
	@echo "  make dgem-up          Ensure both dgem (:8080/:8095) and AX (:8090) local stacks are up"
	@echo "  make dgem-status      Show status of both dgem and AX local stacks"
	@echo "  make dgem-down        Stop both dgem and AX local stacks"
	@echo "  make dgem-cloudrun-down Tear down Cloud Run GPU service and switch :8095 gateway back to local Metal (:8080)"
	@echo "  make dgem-01          Run dgem + Genkit systemonex & ToolApproval inside Apple container"
	@echo "  make dgem-02          Run declarative genkit-runner + dgem Streamable HTTP MCP in Apple container"
	@echo "  make dgem-03          Run 1-to-3 Hesitation-gated scale-to-zero specialist router swarm"
	@echo "  make agy-01           Run Antigravity (agy) Phase 1 non-decision baseline on AX"
	@echo "  make agy-02           Run Antigravity (agy) Phase 2 cascading dgem PreToolUse safety gate + ax ssh HITL"
	@echo "  make swarm-01         Run 01-hello-swarm (8 parallel microVMs)"
	@echo "  make swarm-02         Run 02-repo-inspector (Workspace git clones)"
	@echo "  make swarm-03         Run 03-seed-matrix (6-node parameter sweep)"
	@echo "  make swarm-04         Run 04-review-panel (3 Gemini code reviewers)"
	@echo "  make swarm-05         Run 05-debate (Adversarial Proposer & Critic)"
	@echo "  make swarm-06         Run 06-map-reduce (3 Mappers + 1 Reducer)"
	@echo "  make swarm-07         Run 07-suspend-resume (Volume persistence lifecycle)"
	@echo "  make swarm-08         Run 08-spec-config-metadata (Task.spec.config & loopback metadata)"
	@echo "  make build-recorder   Build viz/recorder/ax-trace"
	@echo "  make viz-build        Typecheck and build the web visualizer"
	@echo "  make viz-preview      Serve the built web visualizer locally"

STACK_SCRIPT := $(if $(wildcard $(SUBSTRATE_LOCAL_REPO)/scripts/ax-stack.sh),$(SUBSTRATE_LOCAL_REPO)/scripts/ax-stack.sh,$(AX_REPO)/examples/ate_local/local-stack.sh)

stack-up:
	@if [[ ! -x "$(STACK_SCRIPT)" ]]; then \
		echo "Error: neither $(SUBSTRATE_LOCAL_REPO)/scripts/ax-stack.sh nor $(AX_REPO)/examples/ate_local/local-stack.sh found." >&2; \
		echo "Clone https://github.com/ghchinoy/substrate-local into $(SUBSTRATE_LOCAL_REPO)." >&2; \
		exit 1; \
	fi
	"$(STACK_SCRIPT)" up

stack-status:
	@"$(STACK_SCRIPT)" status

stack-down:
	@"$(STACK_SCRIPT)" down

check: okf-validate
	bash -n scripts/*.sh swarm/*.sh genkit/*.sh dgem/*.sh agy/*.sh hero-demo/*.sh crostini/*.sh crostini/samples/*.sh
	cd viz/recorder && go build -o /dev/null ./... && go vet ./...
	cd crostini/samples/a2a-duo && go build -o /dev/null ./... && go vet ./...
	cd dgem/router && go build -o /dev/null ./... && go vet ./...
	cd genkit && go build -o /dev/null ./... && go vet ./...

rc-static:
	./scripts/rc-check.sh --tier static $(if $(RC_VERSION),--rc $(RC_VERSION),)

rc-quick:
	./scripts/rc-check.sh --tier quick $(if $(RC_VERSION),--rc $(RC_VERSION),)

rc-full:
	./scripts/rc-check.sh --tier full $(if $(RC_VERSION),--rc $(RC_VERSION),)

rc-bench:
	./scripts/rc-check.sh --tier bench $(if $(RC_VERSION),--rc $(RC_VERSION),)

okf-validate:
	@if [[ -n "$(OKF_VALIDATE_PY)" && -f "$(OKF_VALIDATE_PY)" ]]; then \
		python3 "$(OKF_VALIDATE_PY)" okf --strict; \
	fi
	$(BINDER) validate okf --strict
	$(BINDER) review okf --strict --require-tier human-reviewed
	$(OKF_PROTO) export okf --format json >/dev/null

agent-image:
	container build -t ax-agent-local:latest -f swarm/agent-image/Containerfile swarm/agent-image

ax-images-local:
	@if [[ -d "$(AX_IMAGES_REPO)" ]]; then \
		$(MAKE) -C "$(AX_IMAGES_REPO)" apple-local; \
	else \
		echo "Warning: $(AX_IMAGES_REPO) not found; building local fallback ax-agent-local:latest..."; \
		$(MAKE) agent-image; \
	fi

genkit-apple:
	./genkit/run-apple-container.sh

hero-demo:
	./hero-demo/run-live.sh

dgem-up:
	./dgem/ensure-stack.sh up

dgem-status:
	./dgem/ensure-stack.sh status

dgem-down:
	./dgem/ensure-stack.sh down

dgem-cloudrun-down:
	./dgem/ensure-stack.sh cloudrun-down

dgem-01:
	./dgem/01-tool-approval-microvm.sh

dgem-02:
	./dgem/02-mcp-triage-agent.sh

dgem-03:
	./dgem/03-specialist-router.sh

agy-01:
	./agy/01-phase1-baseline.sh

agy-02:
	./agy/02-phase2-dgem-safety-gate.sh

build-recorder:
	cd viz/recorder && go build -o ax-trace main.go

viz-install:
	cd viz/web && pnpm install

viz-build:
	cd viz/web && pnpm build

viz-dev:
	cd viz/web && pnpm dev

viz-preview:
	cd viz/web && pnpm preview

swarm-01:
	./swarm/01-hello-swarm.sh

swarm-02:
	./swarm/02-repo-inspector.sh

swarm-03:
	./swarm/03-seed-matrix.sh

swarm-04:
	./swarm/04-review-panel.sh

swarm-05:
	./swarm/05-debate.sh

swarm-06:
	./swarm/06-map-reduce.sh

swarm-07:
	./swarm/07-suspend-resume.sh

swarm-08:
	./swarm/08-spec-config-metadata.sh
