#!/usr/bin/env bash
# Adds an issue to the project board if needed and sets its status.
# Usage: board.sh <issue number> <Todo|In Progress|Done>
set -euo pipefail
PATH="$PATH:/c/Program Files/GitHub CLI"

issue=${1:?issue number}
status=${2:?status}
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
owner=${repo%%/*}
project=1

project_id=$(gh project view "$project" --owner "$owner" --format json --jq .id)
item_id=$(gh project item-add "$project" --owner "$owner" --format json --jq .id \
  --url "https://github.com/$repo/issues/$issue")
fields=$(gh project field-list "$project" --owner "$owner" --format json \
  --jq '.fields[] | select(.name=="Status") | .id as $f | .options[] | "\($f) \(.id) \(.name)"')
match=$(grep -iE "^[^ ]+ [^ ]+ $status\$" <<<"$fields") || {
  echo "Unknown status '$status'. Options:" >&2
  cut -d' ' -f3- <<<"$fields" >&2
  exit 1
}
read -r field_id option_id name <<<"$match"
gh project item-edit --id "$item_id" --project-id "$project_id" \
  --field-id "$field_id" --single-select-option-id "$option_id" >/dev/null
echo "#$issue -> $name"
