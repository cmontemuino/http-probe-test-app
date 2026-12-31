# Contributing

## Development workflow

1. Fork the repository
2. Create a branch from `main`
3. Make your change (keep it focused)
4. Run validators locally:
   - `make test`
   - `make lint`
5. Open a pull request

## Commit messages

This repository expects **Conventional Commits** so release automation can generate changelogs.

Examples:

- `feat: add new endpoint`
- `fix: handle missing env var`
- `chore: bump dependency`

## Local development

- Build: `make build`
- Test (race): `make test`
- Fuzz: `make fuzz` (override duration with `FUZZTIME=30s`)
- Lint: `make lint`
- Container build: `make docker-build` (pass `GO_IMAGE_OVERRIDE=<registry>/<image>:<tag>` when Docker Hub is blocked)

## Dependency Updates

This project uses [Dependabot](https://docs.github.com/en/code-security/dependabot) as its only dependency updater (`.github/dependabot.yml`).

- **Schedule**: Weekly version updates on Wednesday (`gomod`, `github-actions`, and `docker`)
- **Auto-merge**: Disabled; every update PR requires review before merge
- **Vulnerability alerts and security updates**: Dependabot alerts are on in the Security tab; Dependabot opens a security-update PR when an alert has a fixed version, and maintainers triage alerts that have no fix

### Reviewing Dependabot PRs

1. **Check the changelog**: Review the release notes linked in the PR description.
2. **Verify CI passes**: Confirm all checks pass before merge.
3. **Major updates**: Review breaking changes and run local tests if needed.

## Security

### Running Security Scans Locally

Before submitting a PR, run these security checks:

```bash
# Go vulnerability check
make govulncheck

# Container vulnerability scan (requires Docker + Trivy installed)
make docker-build
trivy image --severity CRITICAL,HIGH test:local
```

### Security Workflow

All PRs are automatically scanned for:
1. **Code vulnerabilities** (CodeQL)
2. **Container and repository vulnerabilities** (Trivy)

Dependabot vulnerability alerts track dependency advisories in the Security tab; Dependabot opens a security-update PR when an alert has a fixed version, and maintainers triage alerts that have no fix.

If security issues are detected:
- **CRITICAL/HIGH**: CI fails, must be fixed before merge
- **MEDIUM/LOW**: Reported in Security tab, can be addressed later

### Supply Chain Security

Released images include SLSA provenance and SBOM attestations, generated automatically
during the release workflow. See [SECURITY.md](SECURITY.md) for verification instructions.

### OpenSSF Scorecard

This project is monitored by [OpenSSF Scorecard](https://scorecard.dev/viewer/?uri=github.com/cmontemuino/http-probe-test-app),
which evaluates security practices. When contributing, keep in mind:
- Keep readable tags in workflow files and pin commits in `.github/workflows/actions.lock` (never edit `actions.lock` by hand; run `gh actions-lock` after you add or change a `uses:` line)
- Use conventional commits
- Keep dependencies up to date

### Reporting Security Issues

**Do not open public issues for security vulnerabilities.**

Use GitHub Security Advisories: https://github.com/cmontemuino/http-probe-test-app/security/advisories

See [SECURITY.md](SECURITY.md) for details.
