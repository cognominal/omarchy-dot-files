# Global preferences

Every agent reads this file: `~/.claude/CLAUDE.md` links here, and
`~/.codex/AGENTS.md`, `~/.gemini/GEMINI.md`, `~/.config/opencode/AGENTS.md`
and `~/.pi/agent/AGENTS.md` link to that; omp loads `~/.claude/CLAUDE.md`
itself.

- When mentioning a file path or URL worth reusing (in a response, after creating/editing/finding a file, or after creating/finding a link), copy it to the clipboard with `wl-copy` (e.g. `echo -n '/some/path' | wl-copy` or `echo -n 'https://example.com' | wl-copy`) instead of just printing it.
- `~/git/cognominal---pr-drafts` (linked from `~/pr-drafts`; https://github.com/cognominal/pr-drafts) tracks every upstream PR and issue prepared for me, and every issue filed in my own repos (such as cognominal/rak). Whenever you prepare, change, test, submit, file or learn the fate of one, follow the `pr-drafts` skill: update the draft and the README, then commit and push. Never post the PRs or issues themselves unless asked.
- Markdown I'll read in a terminal: tables must fit an 80-column `glow -p` without wrapping cells. Keep cells to a word or two and put the detail in prose or lists below the table.
- In any file meant to last (docs, READMEs, drafts, memory), never cite paths under `/tmp`, a Claude scratchpad or other temporary directories: they get wiped. Move what matters somewhere durable first and cite that.
- Main clones live in `~/git/<owner>---<repo>` (made with `clone`), and every linked worktree in `~/wt/<owner>---<repo>/<branch>` (`~/wt` is `~/.local/share/tuios/worktrees`): create one with `tuios worktree new` or `tuios-workspace-dev`, never with `git worktree add` into `~/git`.
- Remove the git worktree of a branch once that branch is merged (into `rak` in cognominal/rak, else into the main branch): `git worktree remove`, keeping the branch (worktrees holding a submodule need `--force`, once `git status --ignored` and `git submodule foreach git status` show nothing but build output). Skip a worktree that has uncommitted changes, or that a pane, an agent or a running process still uses, and say which ones you skipped and why. Work that goes on after the merge goes on the branch it was merged into.

## Claude Code only

- When a session is renamed (`/rename`) and it runs in a tuios pane (`$TUIOS_PANE_ID` is set), rename the pane to match: `tuios set-window -w "$TUIOS_PANE_ID" --name 'NEW-NAME'`.
