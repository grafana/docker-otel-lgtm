# AGENTS.md

This file provides guidance to AI coding agents when working with code in this repository.

## Project Overview

docker-otel-lgtm is an all-in-one OpenTelemetry backend Docker image for
development, demo, and testing. It bundles Grafana, Prometheus, Tempo, Loki,
Pyroscope, and OpenTelemetry Collector into a single container.

## Build & Run Commands

All development tasks use [mise](https://github.com/jdx/mise) as the task
runner. Tool versions (Go, Java, Rust, lychee) are pinned in `mise.toml`.

```bash
# Build Docker image (tag defaults to "latest")
mise run build-lgtm dev1

# Run Docker image
mise run lgtm dev1

# Run locally built image
mise run local-lgtm
```

The build script (`build-lgtm.sh`) auto-detects Podman, Docker, WSL containers
(`wslc`), or Apple Container in that order. On Windows, `build-lgtm.cmd`
detects Podman, Docker, then `wslc`. Set `CONTAINER_RUNTIME_OVERRIDE` to
`docker`, `podman`, `wslc`, or `container` to force a specific runtime
(`container` is Apple-only; `build-lgtm.cmd` accepts `docker`, `podman`, or
`wslc`). In Bash scripts, `wslc` auto-detection is gated to WSL (resolving
`wslc` or `wslc.exe`); on native Windows or Git Bash, use `build-lgtm.cmd` /
`run-lgtm.ps1`. `wslc` is checked **before** `container` to avoid confusing it
with Apple Container.

## Testing

Acceptance tests use [OATS](https://github.com/grafana/oats) (OpenTelemetry
Acceptance Tests). The root `oats-config.yaml` discovers per-example
`oats-case.yaml` files that validate traces (TraceQL), metrics (PromQL), logs
(LogQL), and profiles.

```bash
# Run all acceptance tests
mise run acceptance-tests

# Run a single example's tests (build first)
mise run build-lgtm dev1
oats --no-cache --lgtm-version dev1 --timeout 5m examples/nodejs
```

## Linting

```bash
# Auto-fix and verify (recommended dev workflow)
mise run lint:fix

# Verify only (same command used in CI)
mise run lint
```

After running `lint:fix`, always review the changed files before committing —
auto-fixes may produce unexpected results.

Go code uses `.golangci.yml`. Markdown uses
`.rumdl.toml`. EditorConfig rules live in `.editorconfig`.

### Renovate Tracked Deps Linter

`mise run lint` verifies that `.github/renovate-tracked-deps.json` stays in
sync with what Renovate actually tracks. If the snapshot is stale, run
`mise run lint:fix` and commit the result. The lint tasks use
[hk](https://github.com/jdx/hk), configured in `hk.pkl`;
[flint](https://github.com/grafana/flint) supplies the `renovate-deps` and
`lychee` checker adapters.

## Architecture

### Docker Image (docker/)

The Dockerfile is a multi-stage build on `redhat/ubi9`. The builder stage
downloads each component via individual `download-*.sh` scripts, using cosign
verification for the OpenTelemetry Collector and SHA256 checksum verification
for other components. Each component has a `run-*.sh` startup script.
`run-all.sh` is the container entrypoint that starts all services.

### Example Applications (examples/)

Language-specific demo apps that emit OpenTelemetry data:

- `examples/java` (port 8080) - Maven + OTel Java Agent
- `examples/go` (port 8081) - Go workspace (`go.work` at repository root)
- `examples/python` (port 8082) - Python + auto-instrumentation
- `examples/dotnet` (port 8083) - .NET/C#
- `examples/nodejs` (port 8084) - Node.js

Most examples have a `docker-compose.oats.yml`, a `run.sh` script, and an
`oats-case.yaml` for acceptance tests. The root `oats-config.yaml` lists the
cases.

### Key Ports

| Service    | Port |
|------------|------|
| Grafana    | 3000 |
| OTLP gRPC  | 4317 |
| OTLP HTTP  | 4318 |
| Pyroscope  | 4040 |
| Prometheus | 9090 |

### OTel Collector Configuration

The collector config is split across `docker/otelcol-config.yaml` (base) and
`docker/otelcol-config-export-http.yaml` (external export). To test the merged
config (run inside the container where the binary is at
`/otel-lgtm/otelcol-contrib/otelcol-contrib`):

```bash
/otel-lgtm/otelcol-contrib/otelcol-contrib \
  --config docker/otelcol-config.yaml \
  --config docker/otelcol-config-export-http.yaml \
  print-initial-config \
  --feature-gates otelcol.printInitialConfig > merged.yaml
```

## Component Versions

All component versions are declared as `ARG` directives in `docker/Dockerfile`
with Renovate annotations for automated dependency updates. Version bumps are
made there, not elsewhere.

## Release Process

Releases are automated weekly (Friday 09:00 UTC) via GitHub Actions if
`docker/` has changed. Version auto-increments based on component changes.
Releases are immutable once published.
