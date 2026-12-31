#!/usr/bin/env bash
set -euo pipefail

die() {
  echo "ERROR: $*" >&2
  exit 1
}

if (( $# != 2 )); then
  die "usage: $0 <tag> <event_sha>"
fi

TAG="$1"
EVENT_SHA="$2"

TAG_RE='^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
if [[ ! "${TAG}" =~ ${TAG_RE} ]]; then
  die "invalid release tag format: ${TAG}"
fi

SHA_RE='^[0-9a-f]{40}$'
if [[ ! "${EVENT_SHA}" =~ ${SHA_RE} ]]; then
  die "invalid event commit SHA format: ${EVENT_SHA}"
fi

if ! git fetch -q --no-tags origin "+refs/heads/main:refs/remotes/origin/main"; then
  die "failed to fetch main from origin"
fi

if ! git fetch -q --no-tags origin "+refs/tags/${TAG}:refs/tags/${TAG}"; then
  die "tag does not exist on origin: ${TAG}"
fi

if ! SHA="$(git rev-parse --verify "refs/tags/${TAG}^{commit}")"; then
  die "tag does not resolve to a commit: ${TAG}"
fi

if [[ "${SHA}" != "${EVENT_SHA}" ]]; then
  die "tag commit (${SHA}) does not match event commit (${EVENT_SHA})"
fi

if ! git merge-base --is-ancestor "${SHA}" refs/remotes/origin/main; then
  die "commit ${SHA} is not an ancestor of origin/main"
fi

printf 'tag=%s\nsha=%s\n' "${TAG}" "${SHA}"
