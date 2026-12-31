# Changelog

## [0.6.1](https://github.com/cmontemuino/http-probe-test-app/compare/v0.5.0...v0.6.1) (2026-12-31)


### Features

* add `SHUTDOWN_DELAY_SECONDS` (default `0`); keep serving without changing readiness during the delay, then start the drain timeout ([#32](https://github.com/cmontemuino/http-probe-test-app/issues/32)) ([f21c669](https://github.com/cmontemuino/http-probe-test-app/commit/f21c669937a1d37923cf810af1341cbd59fdcd14))


### Continuous Integration

* check out the event commit in release jobs ([#46](https://github.com/cmontemuino/http-probe-test-app/issues/46)) ([0e33d55](https://github.com/cmontemuino/http-probe-test-app/commit/0e33d556b2fa62a5a1f571f37874b5650ba9ce7a))

## [0.5.0](https://github.com/cmontemuino/http-probe-test-app/compare/v0.4.0...v0.5.0) (2026-05-19)


### Features

* add ROLLOUT_LABEL environment variable ([#24](https://github.com/cmontemuino/http-probe-test-app/issues/24)) ([4349716](https://github.com/cmontemuino/http-probe-test-app/commit/43497165b1c7bfbe7cfa3bd791d7fe8cac773b06))

## [0.4.0](https://github.com/cmontemuino/http-probe-test-app/compare/v0.3.0...v0.4.0) (2026-04-14)


### Features

* add graceful shutdown with SIGTERM handling ([#19](https://github.com/cmontemuino/http-probe-test-app/issues/19)) ([10f58ad](https://github.com/cmontemuino/http-probe-test-app/commit/10f58ad2369ae88340882a9cee165d246c23ee3f))

## [0.3.0](https://github.com/cmontemuino/http-probe-test-app/compare/v0.2.0...v0.3.0) (2026-04-14)


### Features

* **ci:** add SLSA provenance and SBOm attestations ([#11](https://github.com/cmontemuino/http-probe-test-app/issues/11)) ([4ea7fd5](https://github.com/cmontemuino/http-probe-test-app/commit/4ea7fd5ae7706f2b64eac29b17f4680062dc5f88))

## [0.3.0](https://github.com/cmontemuino/http-probe-test-app/compare/v0.2.0...v0.3.0) (2026-04-14)


### Features

* **ci:** add SLSA provenance and SBOm attestations ([#11](https://github.com/cmontemuino/http-probe-test-app/issues/11)) ([4ea7fd5](https://github.com/cmontemuino/http-probe-test-app/commit/4ea7fd5ae7706f2b64eac29b17f4680062dc5f88))

## [0.2.0](https://github.com/cmontemuino/http-probe-test-app/compare/v0.1.1...v0.2.0) (2026-04-14)


### Features

* add multi-layer security scanning ([#8](https://github.com/cmontemuino/http-probe-test-app/issues/8)) ([06d58fd](https://github.com/cmontemuino/http-probe-test-app/commit/06d58fddfa886aa8a00659f07b046ab06b6eabfc))

## [0.1.1](https://github.com/cmontemuino/http-probe-test-app/compare/v0.1.0...v0.1.1) (2026-04-13)


### Bug Fixes

* **ci:** add specific PAT for release-please ([#5](https://github.com/cmontemuino/http-probe-test-app/issues/5)) ([0da65e6](https://github.com/cmontemuino/http-probe-test-app/commit/0da65e6de79437633d7c5e069ed31fd39618cba3))

## 0.1.0 (2026-04-13)


### Features

* bootstrap repo foundation ([#1](https://github.com/cmontemuino/http-probe-test-app/issues/1)) ([02bd683](https://github.com/cmontemuino/http-probe-test-app/commit/02bd68371baa6645a08ad3f9348fa534e1869ec3))

## Changelog

This project uses **release-please** to manage releases and update this file.
