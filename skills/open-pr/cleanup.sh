#!/usr/bin/env bash
# Remove a pushed PR branch's worktree and local branch, once nothing on them is missing from
# origin. Run from outside that worktree.
# With <ticket>, given on the ticket's last PR, also remove the ticket's WIP label.
# Every run also removes WIP from closed issues: a ticket closed by hand has no last PR, and
# deletes the main checkout's untracked e2e/screenshots/: screenshots taken there block the deploy.
# Usage: cleanup.sh <branch> [<ticket>]
set -euo pipefail

branch=${1:?usage: cleanup.sh <branch> [<ticket>]}
ticket=${2:-}

wt=$(git worktree list --porcelain | awk -v b="branch refs/heads/$branch" '
  /^worktree / { path = substr($0, 10) }
  $0 == b      { print path }')
echo "branch: $branch"
echo "worktree: ${wt:-none}"

if [ -n "$wt" ]; then
  if [ "$(cd "$wt" && pwd -P)" = "$(git rev-parse --show-toplevel)" ]; then
    echo "error: run from outside $wt (ExitWorktree with keep first)" >&2
    exit 1
  fi
  dirty=$(git -C "$wt" status --porcelain)
  if [ -n "$dirty" ]; then
    echo "error: $wt has uncommitted or untracked files:" >&2
    echo "$dirty" >&2
    exit 1
  fi
fi

if ! git fetch --quiet origin "$branch"; then
  echo "error: origin has no branch $branch; push it first" >&2
  exit 1
fi
unpushed=$(git log --oneline "origin/$branch..$branch")
if [ -n "$unpushed" ]; then
  echo "error: $branch has commits not on origin:" >&2
  echo "$unpushed" >&2
  exit 1
fi
echo "origin/$branch has every commit of $branch"

if [ -n "$wt" ]; then
  # A process left running in the worktree (a dev server, a backgrounded shell) keeps the
  # agent that started it open after its report.
  real_wt=$(cd "$wt" && pwd -P)
  killed=0
  for p in /proc/[0-9]*; do
    cwd=$(readlink "$p/cwd" 2>/dev/null) || continue
    case "$cwd/" in
      "$real_wt"/*)
        pid=${p#/proc/}
        echo "killing $pid (cwd $cwd): $(tr '\0' ' ' <"$p/cmdline" 2>/dev/null | cut -c1-150)"
        kill "$pid" 2>/dev/null || echo "  $pid already gone"
        killed=$((killed + 1))
        ;;
    esac
  done
  [ "$killed" -eq 0 ] && echo "no processes in $wt"
  git worktree remove "$wt"
  echo "removed worktree $wt"
fi
git branch -D "$branch"
main_wt=$(git worktree list --porcelain | awk '/^worktree / { print substr($0, 10); exit }')
shots="$main_wt/e2e/screenshots"
if [ -d "$shots" ] && [ -z "$(git -C "$main_wt" ls-files e2e/screenshots)" ]; then
  rm -rf "$shots"
  echo "removed $shots"
else
  echo "no untracked screenshots in $main_wt"
fi
if [ -n "$ticket" ]; then
  gh issue edit "$ticket" --remove-label WIP
  echo "removed WIP from #$ticket"
fi
stale=$(gh issue list --state closed --label WIP --json number --jq '.[].number')
for n in $stale; do
  gh issue edit "$n" --remove-label WIP
  echo "removed stale WIP from closed #$n"
done
