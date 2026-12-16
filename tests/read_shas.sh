#!/bin/bash
set -euo pipefail

export HEAD_SHA=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
export BASE_REF=parent
export BASE_SHA=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
export GITHUB_TOKEN=test GITHUB_API_URL=https://api.example.com GITHUB_REPOSITORY=owner/repo PR_NUMBER=1
live_head=$HEAD_SHA
live_ref=$BASE_REF
live_sha=cccccccccccccccccccccccccccccccccccccccc

curl() {
  printf '{"head":{"sha":"%s"},"base":{"ref":"%s","sha":"%s"}}\n' \
    "$live_head" "$live_ref" "$live_sha"
  return "${status:-0}"
}

check_shas() {
  local expected_base=$1
  local actual
  actual=$(source ./read_shas.sh)
  if [[ "$actual" != "HEAD_SHA=$HEAD_SHA"$'\n'"BASE_SHA=$expected_base" ]]; then
    echo "Expected head $HEAD_SHA and base $expected_base, got $actual" >&2
    exit 1
  fi
}

check_shas "$live_sha"
live_sha=$BASE_SHA check_shas "$BASE_SHA"
live_head=$BASE_SHA check_shas "$BASE_SHA"
live_ref=main check_shas "$BASE_SHA"
live_sha=invalid check_shas "$BASE_SHA"
status=22 check_shas "$BASE_SHA"
