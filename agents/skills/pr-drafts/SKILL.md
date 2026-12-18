---
name: pr-drafts
description: Keep ~/git/pr-drafts, the status page of upstream PRs and issues prepared but not posted, up to date. Use whenever you prepare, change, test, submit or learn the fate of a PR or issue for an upstream repo, or edit ~/git/pr-drafts.
---

# pr-drafts

`~/git/pr-drafts` (public: https://github.com/cognominal/pr-drafts) tracks every upstream PR and issue prepared for the user but not yet posted. Never post the PRs or issues themselves unless asked.

## Layout

- One folder per upstream repo (`moarvm/`, `nqp/`, `roast/`, `rakudo/`, `tuios/`, ...).
- Each folder holds the `git format-patch` files and the PR or issue bodies to paste (`pr-<branch>.md`, `issue-<topic>.md`).
- `README.md` is the status page. It links every file by its path.

## README.md

Group items into series, one `#` section per series. Each series states:

- **Trigger:** what started the work, such as a crash, a failing test, a user request or a feature idea. Required when the series spans several repos, so a reader of one repo's PR can see why the others exist.
- **Claude session:** the full session ID, the `cd <dir> && claude --resume <id>` command, and the transcript path under `~/.claude/projects/`. Local sessions have no web link.
- An overview table, then one `###` section per item with status, branch and commit, patch, PR body, dependencies, what was tested, and how to submit.

Status values: tested, unsubmitted, submitted, accepted, open (no fix yet). Record dependencies between items, including across repos.

Tables must fit an 80-column `glow -p` without wrapping cells: one or two words per cell, details in the sections below. Check with `timeout 10 glow -s notty -w 80 README.md </dev/null`, stripping OSC 8 hyperlink escapes before measuring. Plain `glow` without `</dev/null` hangs waiting for a terminal.

## Only durable paths

Never cite a path under `/tmp`, a Claude scratchpad or any other temporary directory in pr-drafts files: it will be gone when the reader looks. Before recording a branch or file, move it somewhere durable (a worktree in `~/wt/<owner>---<repo>/<branch>` of the clone in `~/git/<owner>---<repo>`, a patch in the repo folder) and cite that.

## Every change

Update the matching draft and the README, then commit and push. Another session may have pushed: `git pull --ff-only` first.
