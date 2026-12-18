# tuios-workspace-dev

> Create a tuios session backed by a new git worktree in ~/wt, with workspaces 1 harness, 2 nvim, 3 lg, 4 zsh or irak.
> Personal script, bound to SUPER + N, aliased to `twd` in zsh; see `tuios-workspace-dev --help`.

- Create a dev session for a named worktree, from the repo you run this from (harness Claude Code; outside tuios it attaches in this terminal):

`tuios-workspace-dev {{worktree_name}}`

- Use omp (DeepSeek via OpenRouter) as the harness:

`tuios-workspace-dev --harness omp {{worktree_name}}`

- Force zsh, or irak, on workspace 4 (default: irak in rak repos):

`tuios-workspace-dev --shell {{zsh|irak}} {{worktree_name}}`

- Create it without switching to it:

`tuios-workspace-dev --no-attach {{worktree_name}}`

- In a clone or a worktree: (re)create its session, confirming before closing an old one:

`tuios-workspace-dev`

- Reopen an existing worktree by its branch name, without asking:

`tuios-workspace-dev --yes {{branch}}`

- Be prompted for the name of a new worktree (and the repo, from a keybinding):

`tuios-workspace-dev --new`
