# Security Policy

## Supported Versions

Only the latest release receives security updates.

| Version | Supported |
|---------|-----------|
| latest (0.x) | ✅ |
| older releases | ❌ |

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please report them via GitHub Security Advisories:

1. Go to the [Security tab](https://github.com/cmontemuino/http-probe-test-app/security/advisories)
2. Click "Report a vulnerability"
3. Fill in the details

You should receive a response within 48 hours. If the issue is confirmed, we will:
- Release a patch as soon as possible
- Credit you in the release notes (unless you prefer to remain anonymous)

## Security Scanning

This project uses multiple layers of security scanning:

- **CodeQL**: Static analysis for code-level vulnerabilities (weekly + on PR)
- **Trivy**: Container image and filesystem vulnerability scanning (on PR + release)
- **govulncheck**: Go-specific vulnerability database checks (CI + local)
- **Dependabot**: Automated dependency updates and vulnerability alerts
- **SLSA Provenance**: Signed SLSA v1 build provenance attestations from `.github/workflows/release.yml` for released images
- **SBOM**: Software Bill of Materials generated for every release (SPDX format)
- **Sigstore**: Cryptographic signing of all attestations via GitHub OIDC
- **OpenSSF Scorecard**: Automated security health metrics ([view results](https://scorecard.dev/viewer/?uri=github.com/cmontemuino/http-probe-test-app))

All security findings are tracked in the [Security tab](https://github.com/cmontemuino/http-probe-test-app/security).

## Security Best Practices

When using this container image:

1. **Always use specific versions**: Avoid `latest` tag in production
2. **Monitor security advisories**: Subscribe to this repository's security advisories
3. **Keep updated**: Regularly pull newer versions with security patches
4. **Network isolation**: Run in isolated network environments when testing probe failures
5. **Resource limits**: Set CPU/memory limits to prevent DoS via artificial latency

## Verifying Images

All container images published to GHCR include cryptographic attestations signed with [Sigstore](https://www.sigstore.dev/) via GitHub's OIDC provider.

### Verify with GitHub CLI

Verify SLSA build provenance for a release tag `vX.Y.Z`:

```bash
gh attestation verify oci://ghcr.io/cmontemuino/http-probe-test-app:vX.Y.Z \
  --repo cmontemuino/http-probe-test-app \
  --signer-workflow cmontemuino/http-probe-test-app/.github/workflows/release.yml \
  --source-ref refs/tags/vX.Y.Z \
  --deny-self-hosted-runners
```

Verify the SPDX 2.3 SBOM attestation for the same release tag:

```bash
gh attestation verify oci://ghcr.io/cmontemuino/http-probe-test-app:vX.Y.Z \
  --repo cmontemuino/http-probe-test-app \
  --signer-workflow cmontemuino/http-probe-test-app/.github/workflows/release.yml \
  --source-ref refs/tags/vX.Y.Z \
  --deny-self-hosted-runners \
  --predicate-type https://spdx.dev/Document/v2.3
```

### Download attestations

```bash
# Build provenance (SLSA v1)
gh attestation download oci://ghcr.io/cmontemuino/http-probe-test-app:vX.Y.Z \
  --repo cmontemuino/http-probe-test-app \
  --predicate-type https://slsa.dev/provenance/v1

# SBOM (SPDX 2.3)
gh attestation download oci://ghcr.io/cmontemuino/http-probe-test-app:vX.Y.Z \
  --repo cmontemuino/http-probe-test-app \
  --predicate-type https://spdx.dev/Document/v2.3
```

### What the attestation check proves

The `gh attestation verify` commands prove two cryptographic facts about the image digest:

1. A GitHub-hosted run of `.github/workflows/release.yml` in `cmontemuino/http-probe-test-app` signed the attestation.
2. That run used `refs/tags/vX.Y.Z` as its source ref, and the provenance names the source commit.

The attestation check alone does not prove who created the tag or that the commit was on `main`.
Older releases such as `v0.5.0` pass these commands even though they predate the tag ruleset and the `verify-ref` guard.

### What the release process adds

Starting with the first release built after the `verify-ref` guard and the `release-tags` ruleset (planned: `v0.6.1`), two process controls apply:

1. Only the repository owner can create, move, or delete `v*` tags.
2. `.github/workflows/release.yml` runs only on a tag push, and its `verify-ref` job verifies that the pushed tag matches `vX.Y.Z` and resolves to the event commit on `main` before publishing.

`v0.6.0` exists only as a GHCR image built before the guard from `f21c6699`; it has no Git tag or GitHub release and is not covered by the process controls.

These are release process controls, not cryptographic properties of the attestation.
If you need evidence that a release ran the guard, open the workflow run linked from the provenance and confirm that `verify-ref` passed.

Not covered by these controls:

- Independent review: the repository owner can merge pull requests using the `main-review` bypass.
- Releases published before the first guarded release.
- Images built from a modified workflow on a branch: those fail the verification commands above because their source ref is not a tag.

### Inspect online

- [GitHub Attestations](https://github.com/cmontemuino/http-probe-test-app/attestations)
- [Sigstore Transparency Log](https://search.sigstore.dev/)

### Policy enforcement

For production deployments, consider enforcing provenance verification using:
- [Sigstore Policy Controller](https://docs.sigstore.dev/policy-controller/overview/)
- [Kyverno](https://kyverno.io/)
- [Ratify](https://ratify.dev/)

## Vulnerability Disclosure Timeline

- **0–48h**: Initial response to report
- **2–7 days**: Vulnerability confirmation and patch development
- **7–14 days**: Release with security fix and public disclosure
