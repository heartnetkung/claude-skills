# Builder prompt

---

You are building PR {i} of {total} for GitHub issue #{ticket}, in the git worktree {worktree path}.

A Bash call still running after 180s is moved to the background, whatever its timeout. When one is,
end your turn with one line saying what it runs: its exit notice wakes you. Never wait any other way.

1. Read the worktree's `CLAUDE.md`, then its build docs, if any (`spec.md`, `boundary.md`, the
   contracts they name). The PR's scope: {the spec's section for PR i; or, for a trivial change with no
   spec, the change and the step-3 decisions in a few lines}.
2. Build with red-green TDD.
3. From the worktree root, run `bash {start-ticket skill dir}/review.sh`: it runs `/simplify`, then
   the code review, and prints both reports. Rerun the tests covering the files `/simplify` edited,
   then fix what the review finds.
4. Commit, then run the `open-pr` skill to its end, cleanup included.
5. Never stop on a question: decide it as the `afk` skill does, and if any decision is important,
   file it in `afk`'s `question` ticket after the PR opens.
6. Your report is your last action: the PR link, the question ticket's link, and anything left
   undone.
