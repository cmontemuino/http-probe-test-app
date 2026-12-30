# http-probe-test-app

[![CI](https://github.com/cmontemuino/http-probe-test-app/actions/workflows/ci.yml/badge.svg)](https://github.com/cmontemuino/http-probe-test-app/actions/workflows/ci.yml)
[![CodeQL](https://github.com/cmontemuino/http-probe-test-app/workflows/CodeQL/badge.svg)](https://github.com/cmontemuino/http-probe-test-app/actions/workflows/codeql.yml)
[![Trivy](https://github.com/cmontemuino/http-probe-test-app/workflows/Trivy%20Container%20Scan/badge.svg)](https://github.com/cmontemuino/http-probe-test-app/security/code-scanning)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/cmontemuino/http-probe-test-app/badge)](https://scorecard.dev/viewer/?uri=github.com/cmontemuino/http-probe-test-app)

A small HTTP service to **exercise Kubernetes liveness/readiness probes** and related monitoring:
artificial latency, configurable failure modes, and Prometheus metrics.

## Endpoints

| Endpoint | Method | Description |
|---|---:|---|
| `/` | GET | Returns a simple text response; increments metrics. |
| `/healthz` | GET | Liveness endpoint (200/500). Supports `?fail=1` override. |
| `/readyz` | GET | Readiness endpoint (200/503). Supports delay/toggle/thresholds. |
| `/toggle-ready` | POST | Toggles readiness state (affects `/readyz` and `/info`). |
| `/info` | GET | JSON info (version, commit, uptime, readiness, env). |
| `/metrics` | GET | Prometheus metrics. |

## Configuration (environment variables)

| Name | Default | Notes |
|---|---|---|
| `PORT` | `8080` | HTTP listen port. |
| `PREFIX` | `dummy` | Metrics prefix (e.g. `probe_test_requests_total`). |
| `CLUSTER_LABEL` | `unknown` | Exported as a metrics label and returned by `/info`. |
| `ROLLOUT_LABEL` | `v0` | Arbitrary rollout identifier returned by `/info` as `rollout_label`. Useful for tracking active rollout stages without modifying the container image. |
| `POD_NAME` | `unknown` | Metrics label + `/info`. |
| `NAMESPACE` | `unknown` | `/info`. |
| `NODE_NAME` | `unknown` | Metrics label + `/info`. |
| `ENVIRONMENT` | `development` | `/info`. |
| `EXTRA_LATENCY_MS` | `0` | Adds fixed latency to `/` responses. |
| `LATENCY_JITTER_MS` | `0` | Adds random extra latency (0..N) on top of `EXTRA_LATENCY_MS`. |
| `FAIL_LIVENESS_AFTER_N_REQUESTS` | `0` | If >0, `/healthz` returns 500 after N total requests. |
| `FAIL_READINESS_AFTER_N_REQUESTS` | `0` | If >0, `/readyz` returns 503 after N total requests. |
| `READY_DELAY_SECONDS` | `0` | If >0, `/readyz` returns 503 until delay elapses after start. |
| `SHUTDOWN_DELAY_SECONDS` | `0` | If >0, keeps serving for this many seconds after SIGTERM/SIGINT before starting graceful shutdown. Readiness is unchanged. |
| `SHUTDOWN_TIMEOUT_SECONDS` | `5` | Graceful shutdown timeout on SIGTERM/SIGINT. |
| `CRASH_ON_BOOT` | `false` | If true, the process panics after `CRASH_DELAY_SECONDS`. Unset or invalid values mean no crash. See [Simulating a crash at startup](#simulating-a-crash-at-startup). |
| `CRASH_DELAY_SECONDS` | `0` | Seconds to run normally before the `CRASH_ON_BOOT` panic. `0` panics before the HTTP server starts. Ignored unless `CRASH_ON_BOOT` is true. |

## Graceful Shutdown

The service handles `SIGTERM` and `SIGINT` signals for clean shutdown. When a signal is received:

1. The server keeps serving requests for `SHUTDOWN_DELAY_SECONDS` (default `0`), without changing readiness
2. The server stops accepting new connections
3. In-flight requests are allowed to complete (up to `SHUTDOWN_TIMEOUT_SECONDS`, starting after the delay)
4. The process exits with code 0

This follows the Kubernetes pod termination lifecycle: kubelet sends SIGTERM, the app drains,
and kubelet sends SIGKILL after `terminationGracePeriodSeconds` (default 30s) if the process
is still running. Set `terminationGracePeriodSeconds` higher than the combined shutdown delay
and timeout, allowing time for any preStop hook as well.

## Simulating a crash at startup

Set `CRASH_ON_BOOT=true` to make the process panic and the container exits with code 2.

`CRASH_DELAY_SECONDS` controls when the panic happens:

- `0` (default): right after the configuration is loaded, before the HTTP server starts.
  The pod never becomes ready.
- `N` greater than 0: `N` seconds after start. Until then the app serves requests and
  passes its probes.

To make pods crash source both variables from a `ConfigMap`:

```yaml
env:
- name: CRASH_ON_BOOT
  valueFrom:
    configMapKeyRef:
      name: http-probe-test-app
      key: crash_on_boot
      optional: true
- name: CRASH_DELAY_SECONDS
  valueFrom:
    configMapKeyRef:
      name: http-probe-test-app
      key: crash_delay_seconds
      optional: true
```

The values are resolved when a container starts, so changing the ConfigMap does not affect
running containers. To run a test follow below steps:

1. Set `crash_on_boot: "true"` in the ConfigMap, and optionally `crash_delay_seconds`.
   The values must be quoted strings.
2. Restart the workload. Every container that starts from now on panics.
3. Set `crash_on_boot` back to `"false"` to recover. A crashing container reads the
   values again on its next restart attempt. Delete the pods to recover sooner.

While `crash_on_boot` is true, every new container crashes, including those started by a
scale-up or a node drain. With `optional: true`, a missing ConfigMap or key leaves the
variable unset, which means no crash.

## Quick start (container)

```bash
docker run --rm -p 8080:8080 ghcr.io/cmontemuino/http-probe-test-app:latest
curl -sSf http://localhost:8080/healthz
```

## Local development

### Prerequisites

- [Go](https://go.dev/dl/) 1.27.5+
- [govulncheck](https://pkg.go.dev/golang.org/x/vuln/cmd/govulncheck) (for `make govulncheck`): `go install golang.org/x/vuln/cmd/govulncheck@latest`
- [golangci-lint](https://golangci-lint.run/welcome/install/) (for `make lint`)
- [Docker](https://docs.docker.com/get-docker/) (for `make docker-build`)

### Build, test, lint

```bash
make build
make test
make lint
```

## Docker

```bash
docker build -t http-probe-test-app:local .
docker run --rm -p 8080:8080 http-probe-test-app:local
```

If your environment blocks Docker Hub (`registry-1.docker.io`), override the pinned Go builder image without editing `Dockerfile`:

```bash
make docker-build GO_IMAGE_OVERRIDE=<internal-registry>/golang:1.27.5
```

## Kubernetes

See `deploy/` for a minimal `Deployment`, `ConfigMap`, and `Service` you can apply to a cluster.

## Supply Chain Security

Every released container image includes cryptographically signed attestations:

| Attestation | Format | Purpose |
|-------------|--------|---------|
| **SLSA Build Provenance** | [SLSA v1](https://slsa.dev/) ([in-toto v1](https://in-toto.io/)) | Signed provenance from `.github/workflows/release.yml` |
| **SBOM** | [SPDX 2.3](https://spdx.dev/) (JSON) | Lists all packages in the image |

Attestations are signed with [Sigstore](https://www.sigstore.dev/) via GitHub's OIDC provider (no manual keys).
They are stored both in GHCR (as OCI artifacts) and via the [GitHub Attestations API](https://github.com/cmontemuino/http-probe-test-app/attestations).

### Verify an image

See [SECURITY.md](SECURITY.md#verifying-images) for the `gh attestation verify` and `gh attestation download` commands for SLSA v1 build provenance and the SPDX 2.3 SBOM attestation, and for what the attestation check proves versus what the release process adds.

### Inspect attestations online

- [GitHub Attestations](https://github.com/cmontemuino/http-probe-test-app/attestations)
- [Sigstore Transparency Log](https://search.sigstore.dev/)

### Policy enforcement

For production Kubernetes clusters, enforce provenance verification before admitting images:
- [Sigstore Policy Controller](https://docs.sigstore.dev/policy-controller/overview/)
- [Kyverno](https://kyverno.io/)
- [Ratify](https://ratify.dev/)

## Security

This project implements comprehensive security scanning:

- **CodeQL**: Automated code security analysis
- **Trivy**: Container vulnerability scanning
- **govulncheck**: Go vulnerability database checks
- **Dependabot**: Automated dependency updates and security alerts

Security findings are tracked in the [Security tab](https://github.com/cmontemuino/http-probe-test-app/security).

See [SECURITY.md](SECURITY.md) for vulnerability reporting and security policies.

## License

Apache-2.0. See `LICENSE`.
