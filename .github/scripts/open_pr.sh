#!/usr/bin/env bash
# Commits the synced Atlanta Fed files on a new branch and opens a pull request.
# Usage: open_pr.sh <check-outcome>   (success | failure | skipped)
# Requires GH_TOKEN (provided by the workflow).
set -euo pipefail

CHECK="$1"
UPSTREAM="Research-Division/policy-rules-database"

SHA=$(gh api "repos/$UPSTREAM/commits/main" --jq .sha)
SHORT=${SHA:0:7}
BRANCH="atlfed-update-$SHORT"

# Same upstream commit already proposed: nothing new to do
if git ls-remote --exit-code --heads origin "$BRANCH" >/dev/null 2>&1; then
  echo "Branch $BRANCH already exists on origin; skipping."
  exit 0
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

git checkout -b "$BRANCH"
git add R data
git commit -m "Update PRD files from Atlanta Fed ($SHORT)"
git push -u origin "$BRANCH"

if [ "$CHECK" = "success" ]; then
  STATUS="Pipeline check passed."
  DRAFT=""
else
  STATUS="**Pipeline check did not pass.** This is a draft. Read the workflow log before merging."
  DRAFT="--draft"
fi

CHANGED=$(sed 's/^/- `/; s/$/`/' changed_files.txt)

cat > pr_body.md <<EOF
Synced from [$UPSTREAM@$SHORT](https://github.com/$UPSTREAM/commit/$SHA).

Files updated:
$CHANGED

$STATUS

Review the diff before merging. If the check failed, see
\`dev/UPDATING_FROM_ATLFED.md\` for what to look for (renamed \`APPLY_...\` switches, leftover objects in the \`.rdata\` files).
EOF

gh pr create --base master --head "$BRANCH" $DRAFT \
  --title "Update PRD files from Atlanta Fed ($SHORT)" \
  --body-file pr_body.md
