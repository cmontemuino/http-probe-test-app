#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERIFY_SCRIPT="${SCRIPT_DIR}/verify-release-ref.sh"

TMPDIR_ROOT="$(mktemp -d)"
cleanup() {
  rm -rf "${TMPDIR_ROOT}"
}
trap cleanup EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

pass() {
  echo "PASS: $*"
}

ORIGIN="${TMPDIR_ROOT}/origin.git"
WORK="${TMPDIR_ROOT}/work"

git init -q --bare "${ORIGIN}"
git init -q -b main "${WORK}"
git -C "${WORK}" config user.name "Test User"
git -C "${WORK}" config user.email "test@example.com"
git -C "${WORK}" config commit.gpgsign false
git -C "${WORK}" config tag.gpgsign false
git -C "${WORK}" remote add origin "${ORIGIN}"

# Commit 1 on main (lightweight tag target)
echo "one" > "${WORK}/file.txt"
git -C "${WORK}" add file.txt
git -C "${WORK}" commit -q -m "first commit on main"
MAIN_C1="$(git -C "${WORK}" rev-parse HEAD)"

# Commit 2 on main (annotated tag target)
echo "two" > "${WORK}/file.txt"
git -C "${WORK}" add file.txt
git -C "${WORK}" commit -q -m "second commit on main"
MAIN_C2="$(git -C "${WORK}" rev-parse HEAD)"

git -C "${WORK}" push -q origin main

# Create lightweight tag on first main commit (ancestor of origin/main)
git -C "${WORK}" tag v0.1.0 "${MAIN_C1}"
# Create annotated tag on tip of main
git -C "${WORK}" tag -a v0.2.0 -m "Release v0.2.0" "${MAIN_C2}"
ANNOTATED_TAG_OBJ="$(git -C "${WORK}" rev-parse refs/tags/v0.2.0)"

# Side branch commit not on main
git -C "${WORK}" checkout -q -b side "${MAIN_C1}"
echo "side" > "${WORK}/side.txt"
git -C "${WORK}" add side.txt
git -C "${WORK}" commit -q -m "commit off main"
SIDE_C="$(git -C "${WORK}" rev-parse HEAD)"
git -C "${WORK}" tag v0.3.0 "${SIDE_C}"

git -C "${WORK}" push -q origin refs/tags/v0.1.0 refs/tags/v0.2.0 refs/tags/v0.3.0

# Clone a fresh checkout to exercise fetching from origin
CLONE="${TMPDIR_ROOT}/clone"
git clone -q "${ORIGIN}" "${CLONE}"

expect_accept() {
  local label="$1"
  local tag="$2"
  local sha="$3"
  local out err_file
  err_file="${TMPDIR_ROOT}/err.txt"

  if ! out="$(cd "${CLONE}" && bash "${VERIFY_SCRIPT}" "${tag}" "${sha}" 2>"${err_file}")"; then
    fail "${label}: expected exit 0, got failure: $(cat "${err_file}")"
  fi

  local expected
  expected="$(printf 'tag=%s\nsha=%s' "${tag}" "${sha}")"
  if [[ "${out}" != "${expected}" ]]; then
    fail "${label}: unexpected output: got [${out}] want [${expected}]"
  fi

  pass "${label}"
}

expect_reject() {
  local label="$1"
  local tag="$2"
  local sha="$3"
  local expected_err="$4"
  local out err_file err
  err_file="${TMPDIR_ROOT}/err.txt"

  if out="$(cd "${CLONE}" && bash "${VERIFY_SCRIPT}" "${tag}" "${sha}" 2>"${err_file}")"; then
    fail "${label}: expected failure, but succeeded with output [${out}]"
  fi

  err="$(cat "${err_file}")"
  if [[ "${err}" != *"${expected_err}"* ]]; then
    fail "${label}: expected error containing [${expected_err}], got [${err}]"
  fi

  if [[ -n "${out}" ]]; then
    fail "${label}: expected empty stdout on failure, got [${out}]"
  fi

  pass "${label}"
}

echo "--- Accept cases"
expect_accept "lightweight tag on main ancestor" "v0.1.0" "${MAIN_C1}"
expect_accept "annotated tag on main tip" "v0.2.0" "${MAIN_C2}"

echo "--- Reject off-main tag"
expect_reject "tag on side commit not on main" "v0.3.0" "${SIDE_C}" "not an ancestor of origin/main"

echo "--- Reject event commit mismatch"
expect_reject "tag commit differs from event commit" "v0.1.0" "${MAIN_C2}" "does not match event commit"
expect_reject "annotated tag object SHA instead of peeled commit" "v0.2.0" "${ANNOTATED_TAG_OBJ}" "does not match event commit"

echo "--- Reject invalid tag names"
for bad_tag in "v1.2" "v01.2.3" "v1.2.3-rc1" "1.2.3" "v1.2.3;id" "\$(id)"; do
  expect_reject "invalid tag name ${bad_tag}" "${bad_tag}" "${MAIN_C2}" "invalid release tag format"
done

echo "--- Reject missing tag"
expect_reject "missing tag on origin" "v9.9.9" "${MAIN_C2}" "tag does not exist on origin"

echo "ALL VERIFY-RELEASE-REF TESTS PASSED"
