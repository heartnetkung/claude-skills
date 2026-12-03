---
name: open-pr
description: Open a pull request whose description carries the evidence a reviewer needs — screenshots of every changed screen at each supported device size for UI work, and the REST API diff plus the persistence-layer changes for backend work. Use when opening a PR for ticket work, or when asked to write or improve a PR description.
---

# A PR the reviewer can judge without checking it out

The description is the review's input. The reviewer should be able to see what changed on
screen, on the wire and in storage from the description alone, and reach for the diff only to
check how.

## 1. Read the ticket and the diff

Read the ticket the branch implements, then `git diff --stat main...HEAD`. Read the full diff
(`git diff main...HEAD -- <files>`) of the files the description makes claims about — routes,
schema and migrations, changed screens — and of every file the ticket does not obviously cover:
those are "Also changed", and only their diff says why. Keep the ticket's done-when
lines beside you: every one is either met by the diff or listed under "Where it departs from
the ticket". Take every claim in the description from the diff, not from memory of the session.

Then collect evidence by what the diff touches: UI, backend, or both.

## 2. UI — every changed screen at every supported size

The screens side by side at each size are how the reviewer checks responsive design at a
glance, without resizing a browser. A single desktop screenshot hides exactly the bugs this
exists to catch.

**The sizes come from the project's responsive design policy in its README**: a list of named
sizes with their pixel dimensions. If the README has none, ask the user which sizes the project
supports, offering laptop 1440×900, tablet landscape 1180×820, tablet portrait 820×1180 and
mobile portrait 390×844 as the default, and write the answer into the README before shooting.
Never choose the sizes yourself: they are a product decision, and the next PR must use the
same ones.

**Shoot with the project's screenshot helper**, as its README documents. If it has none, add
one to the browser test suite the project already has — one function that takes a screen name
and writes one image per size — and document it beside the policy.

Shoot each screen and each state the ticket added or changed: an open menu or dialog, an empty
list and an error are screens of their own.

**Read every image as a first-time user.** Each screen must be understandable on its own at a
glance. Fix and reshoot text that fails this, such as:

- a heading naming a topic, not the task: "Leave" for requesting time off;
- a heading naming something else on the page: "Leave balance" for changing a request;
- a table without column headers;
- a vague button: "Get help" that contacts IT — "Get IT help";
- jargon or internal names;
- a name missing its noun, read right only under its heading: "Sick", "Funeral" — "Sick leave",
  "Funeral support";
- the wrong preposition for the person's part: "Funeral support from Nida" for money paid
  out — "to Nida".

A wording that is a product call goes under "Decisions" with its options.

**Commit the images, link them by SHA, then delete them:**

1. Commit the images alone, in one commit. Note its SHA.
2. Link each image in the description as
   `https://github.com/<owner>/<repo>/blob/<sha>/<path>?raw=true`. A link by SHA still resolves
   after the file is deleted and after the branch is gone, because GitHub keeps a PR's commits.
3. Delete the images in the PR's last commit.

The repository must squash-merge for this to keep the images out of `main`'s history. With a
merge commit they stay there for good; say so in the hand-off if
`gh api repos/{owner}/{repo} --jq .allow_merge_commit` prints `true`.

## 3. Backend — what changed on the wire and in storage

Both lists are derived from the diff: the route definitions, and the schema or migration
files. Write "None" under a heading that has nothing, so the reviewer knows it was checked.

**REST API diff.** One row per route, marked added, changed or removed. For a changed route,
say what changed in the request or the response — a field added, renamed, retyped, removed, or
a new status code — and whether an existing client breaks.

**Persistence diff.** Everything that changes what is stored, or where:

- Database: tables, columns, indexes and constraints added, changed or removed, taken from the
  migration or from the schema definition. Say whether existing rows need a backfill.
- Object storage: each new or changed path pattern (such as
  `gs://<bucket>/decks/{deckId}/revisions/{n}.pptx`), what is written there and what writes it.
- Any other store the diff touches — a cache key, a queue, a file on disk — the same way.

## 4. Write the description

In this order. Drop a section that has nothing to say, except the two backend headings above.

On a PR that is not the ticket's last, the first line is `Part of #<ticket> (PR <i> of <n>).`
instead, and no closing keyword (close, fix, resolve, in any form) comes before `#<ticket>`
anywhere in the body or title: GitHub closes the ticket on a keyword even mid-sentence, as in
"PR 2 … closes #<ticket>".

```markdown
Closes #<ticket>. <One or two sentences: what this PR is, and what it leaves to which ticket.>

## What is here
<One bullet per thing a user or a caller can now do, bold lead word.>

## Where it departs from the ticket
<One bullet per departure, each with its reason. A done-when line met another way goes here.>

## Decisions
<Important obvious questions decided after the plan was approved, one bullet each: where
(UI part, route, how the edge case happens, or which principle and requirement), the problem,
the choice, and why — with the preference that would flip it.>

## Also changed
<Changes outside the ticket's scope, each with why it was needed.>

## Checks
<The commands run and their real results. A skipped or failing check is stated as such.>

## API
| | Route | Change |
|---|---|---|
| added | `POST /decks/{deckId}/revisions` | … |

## Persistence
<Database, then object storage, as in step 3.>

## Screens
<The sizes, and the SHA of the commit that holds the images.>

**<Screen name>**

| <Size 1> | <Size 2> | <Size 3> | <Size 4> |
|---|---|---|---|
| ![](<link>) | ![](<link>) | ![](<link>) | ![](<link>) |
```

## 5. Open it

**Open it conflict-free.** Right before opening, on the PR branch:

1. `git fetch origin main && git merge origin/main`. Merge, never rebase: the repo
   squash-merges, so the merge commit never reaches `main`, and no force-push is needed.
2. Resolve each conflicted file by the intent of both sides, read from
   `git log --oneline $(git merge-base HEAD origin/main)..origin/main -- <file>`.
3. Run the project's check command (its README or CLAUDE.md names it) and commit the merge.
   List each conflicted file and how it was resolved under "Also changed".

**Stop and ask instead** when both sides changed the same logic and keeping both is not
possible, or when the check fails after the merge. Leave the merge uncommitted and explain
the conflict to the user with choices.

Then push the branch — the image commit must be on GitHub before its links resolve — and open
the PR with `gh pr create --base main --body-file`. Do not merge it: the user reviews and merges.

**Never stack a PR on another PR's branch.** A squash merge puts the lower PR on `main` as one new
commit, unrelated to the commits the upper PR was built on, so the upper PR then conflicts with
`main` over every file the two share. If the ticket's previous PR is still open, wait for it to
merge, then branch the next one from `main`.

## 6. Clean up after the push

Once `gh pr create` prints the PR's URL, don't wait for the merge: GitHub holds the branch, and
deletes it on merge. If this session is inside the worktree, `ExitWorktree` with `keep` first.
`TaskStop` (load it with `ToolSearch`) every background shell and monitor you started, by its
task id, including those outside the worktree, which `cleanup.sh` misses: one still running keeps
you open after your report. Then, from the main checkout:

`bash .claude/skills/open-pr/cleanup.sh <branch>`, adding `<ticket>` on the ticket's last PR

With `<ticket>` it also removes the ticket's WIP label, and every run removes WIP from closed issues (a ticket closed by hand has no last PR) and deletes the main checkout's untracked `e2e/screenshots/`, which would block the deploy; the PR's merge closes the ticket through `Closes #<ticket>`. It refuses, and removes nothing, when the
worktree has uncommitted or untracked files or the branch has commits not on origin; resolve
what it lists and rerun. Before removing the worktree it kills every process running in it,
such as a dev server. Relay its output.

Review changes come in a new session: `git fetch origin <branch>`, then
`git worktree add <path> <branch>`.
