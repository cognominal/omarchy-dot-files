# Global preferences

- When mentioning a file path or URL worth reusing (in a response, after creating/editing/finding a file, or after creating/finding a link), copy it to the clipboard with `wl-copy` (e.g. `echo -n '/some/path' | wl-copy` or `echo -n 'https://example.com' | wl-copy`) instead of just printing it.
- `~/git/pr-drafts` (https://github.com/cognominal/pr-drafts) tracks every upstream PR and issue prepared for me but not yet posted. Whenever you prepare, change, test, submit or learn the fate of one, follow the `pr-drafts` skill: update the draft and the README, then commit and push. Never post the PRs or issues themselves unless asked.
- Markdown I'll read in a terminal: tables must fit an 80-column `glow -p` without wrapping cells. Keep cells to a word or two and put the detail in prose or lists below the table.
- In any file meant to last (docs, READMEs, drafts, memory), never cite paths under `/tmp`, a Claude scratchpad or other temporary directories: they get wiped. Move what matters somewhere durable first and cite that.
