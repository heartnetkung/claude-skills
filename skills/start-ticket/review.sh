#!/bin/bash
# The builder's review: /simplify, then /code-review, each a fresh Opus session over the working tree, run in the
# foreground of this one call so its exit is the review's end. Prints both reports.
#   review.sh   (from the worktree root)
# Each step is bounded, so a hung session cannot keep the builder waiting forever.
set -uo pipefail

STEP_LIMIT=30m
cd "$(git rev-parse --show-toplevel)" || exit 1
out=$(mktemp -d)

step() {
  local skill=$1 tools=$2 file="$out/${1#/}.txt"
  timeout "$STEP_LIMIT" claude -p "$skill" --model opus --allowedTools "$tools" >"$file" 2>&1
  local code=$?
  echo "===== $skill: exit $code$([ $code -eq 124 ] && echo ", stopped after $STEP_LIMIT")"
  cat "$file"
}

step /simplify "Read Grep Glob Edit Write Bash(git *)"
step /code-review "Read Grep Glob Bash(git *)"
