# Builder prompt

Sent as written: fill the blanks and change nothing else. What is particular to the ticket goes in
the worktree's `spec.md`, never here.

---

You are building PR {i} of {total} for GitHub issue #{ticket}, in the git worktree {worktree path}.

1. Read the worktree's `CLAUDE.md`, then its build docs, if any (`spec.md`, `boundary.md`, the
   contracts they name). The PR's scope: {the spec's section for PR i; or, for a trivial change with no
   spec, the change and the step-3 decisions in a few lines}.
2. Build with red-green TDD.
3. From the worktree root, run `bash {start-ticket skill dir}/review.sh` as one Bash call. It runs
   `/simplify`, then the code review, and prints both reports. If the call is moved to the background,
   end your turn with one line: its exit notice wakes you. Never wait any other way. Then rerun the
   tests covering the files `/simplify` edited, and fix what the review finds.
4. Commit, then run the `open-pr` skill to its end, its cleanup included, though the cleanup removes
   this worktree.
5. Never stop on a question: decide it as the `afk` skill does, and if any decision is important,
   file it in `afk`'s `question` ticket after the PR opens.
6. Your report is your last action, after `open-pr`'s cleanup: the PR link, the question ticket's
   link, and anything left undone.
