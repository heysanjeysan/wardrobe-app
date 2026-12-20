#!/usr/bin/env bash
# Stores CI screenshots on the `ci-screenshots` branch and posts (or updates) one PR comment showing them.
# Needs: GH_TOKEN, PR, SHA, REPO.
set -euo pipefail

SHORT="${SHA:0:7}"
DIR="pr-$PR/$SHORT"
WORKTREE="$RUNNER_TEMP/shots"

git config --global user.name "github-actions[bot]"
git config --global user.email "41898282+github-actions[bot]@users.noreply.github.com"

if git ls-remote --exit-code --heads origin ci-screenshots >/dev/null 2>&1; then
  git fetch --depth 1 origin ci-screenshots:ci-screenshots
  git worktree add "$WORKTREE" ci-screenshots
else
  git worktree add --detach "$WORKTREE"
  (cd "$WORKTREE" && git checkout --orphan ci-screenshots && git rm -rfq .)
fi

mkdir -p "$WORKTREE/$DIR"
cp screenshots/*.png "$WORKTREE/$DIR/"
(cd "$WORKTREE" && git add . && git commit -qm "Screenshots for PR #$PR at $SHORT" && git push -q origin ci-screenshots)

BASE="https://raw.githubusercontent.com/$REPO/ci-screenshots/$DIR"
img() { echo "<img src=\"$BASE/$1.png\" width=\"220\" alt=\"$2\">"; }

BODY_FILE="$RUNNER_TEMP/comment.md"
{
  echo "<!-- ci-screenshots -->"
  echo "### iPhone screenshots for $SHORT"
  echo
  echo "| Wardrobe | Item page | Edit item | Size picker |"
  echo "|---|---|---|---|"
  echo "| $(img light-wardrobe Wardrobe) | $(img light-item 'Item page') | $(img light-edit 'Edit item') | $(img light-size 'Size picker') |"
  echo
  echo "| New item | Settings | Empty wardrobe | Dark mode |"
  echo "|---|---|---|---|"
  echo "| $(img light-add 'New item') | $(img light-settings Settings) | $(img light-empty 'Empty wardrobe') | $(img dark-wardrobe 'Dark mode wardrobe') |"
  echo
  echo "Sample data only. Taken on the iOS Simulator by the iOS build workflow."
} > "$BODY_FILE"

EXISTING=$(gh api "repos/$REPO/issues/$PR/comments?per_page=100" \
  --jq '[.[] | select(.body | startswith("<!-- ci-screenshots -->")) | .id] | last // empty')
if [ -n "$EXISTING" ]; then
  gh api -X PATCH "repos/$REPO/issues/comments/$EXISTING" -F body=@"$BODY_FILE" >/dev/null
else
  gh api "repos/$REPO/issues/$PR/comments" -F body=@"$BODY_FILE" >/dev/null
fi
echo "Posted screenshots for PR #$PR"
