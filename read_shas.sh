#!/bin/bash
set -eo pipefail

# A restack can deliver two events for the same head with different base SHAs.
# Only refresh the base if the PR hasn't been pushed or retargeted since the event.
if live_base=$(curl -fsS --max-time 10 -H "Authorization: Bearer $GITHUB_TOKEN" \
  "$GITHUB_API_URL/repos/$GITHUB_REPOSITORY/pulls/$PR_NUMBER" |
  jq -er '
    select(.head.sha == env.HEAD_SHA and .base.ref == env.BASE_REF)
    | .base.sha
    | select(type == "string" and test("^[0-9a-f]{40}$"))
  ') && [[ "$live_base" != "$BASE_SHA" ]]; then
  echo "Refreshing base SHA from $BASE_SHA to $live_base" >&2
  BASE_SHA="$live_base"
fi

echo "HEAD_SHA=$HEAD_SHA"
echo "BASE_SHA=$BASE_SHA"
