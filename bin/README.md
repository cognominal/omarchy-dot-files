# bin

Personal scripts. Documented here as they gain enough behavior to need it.

Every script supports `-h` / `--help`, and each has a personal tldr page in
[`tldr-pages/`](tldr-pages/) so `tldr <script>` works offline. After adding
a script or changing its page, run `install-tldr-pages` to refresh the
tldr client cache (`tldr --clear-cache` wipes those pages; re-run the
installer).

## charm-git-repos

Interactive TUI (built on [`gum`](https://github.com/charmbracelet/gum)) for
browsing a GitHub user's repositories and cloning/updating them into a local
`~/git` directory, one status icon at a time.

### Requirements

- `git`
- `gum`
- `gh`, authenticated (`gh auth login`)
- `jq`
- `fd` (or `fdfind` on Debian/Ubuntu)

The script checks for all of these on startup and exits with an error if any
are missing.

### Usage

```sh
charm-git-repos
```

No arguments. Everything is chosen interactively:

1. **Pick a GitHub user.** If `~/git` already contains repos cloned by this
   tool (see naming convention below), you get a fuzzy-filterable list of
   users seen locally (`gum filter`), and can type a new username instead of
   picking one. If `~/git` has no such repos yet, you're just prompted for a
   username (`gum input`).
2. **Repo list.** The script fetches up to 100 repos for that user via
   `gh repo list` and shows each one prefixed with a status icon:

   | Icon   | Meaning                                      |
   |--------|-----------------------------------------------|
   | `1`    | Cloned locally as a shallow clone (`--depth=1`) |
   | ` `    | Not cloned locally                            |
   | `100%` | Cloned and up to date with `origin/HEAD`      |
   | `✔`    | Cloned but behind `origin/HEAD`               |

3. **Pick a repo** (`gum choose`) and the script acts based on its status:

   | Status        | Action                          |
   |---------------|----------------------------------|
   | Not cloned    | `git clone --depth=1 <url> <dest>` |
   | Shallow clone | `git fetch --unshallow`          |
   | Behind        | `git pull --ff-only`             |
   | Up to date    | Nothing — reports it's current   |

### Local layout

Repos are cloned into:

```
~/git/<github_user>---<repo_name>
```

The `<user>---<repo>` naming is what lets step 1 rediscover which GitHub
users you've already pulled repos from, by scanning `~/git` one level deep
with `fd` and matching the `---` separator.

### Notes / gotchas

- Status detection does a `git fetch --dry-run` before comparing
  `HEAD..origin/HEAD`, so it needs network access and a remote named `origin`
  with `HEAD` tracked.
- Updates use `git pull --ff-only`, so a repo with diverged local commits
  will fail to update rather than merge or rebase.
- `gh repo list` is capped at 100 repos per user; users with more repos will
  only see the first 100 returned by the GitHub API.

## tuios-workspace-dev

Spin up a whole dev session in one shot: a new git worktree of a repo, and a
tuios session with an agent harness, nvim, lazygit and a shell, one per
workspace. Bound to SUPER + N in Hyprland, and aliased to `twd` in zsh.

### Requirements

- `tuios` with a running daemon
- `git`
- `jq` (or `jaq` as `jq`)
- the harness on `PATH`: `claude` (Claude Code) by default
- `omarchy-menu-input` and `omarchy-menu-select` for the prompts

### Usage

```sh
tuios-workspace-dev [--harness H] [--shell S] [--no-attach]
                    [--new] [--yes] [WORKTREE_NAME]
```

With a name, the worktree and its branch are created under that name. Without
one, run in a clone or a worktree, that checkout is reopened (or gets its
first session); run elsewhere (SUPER + N), or with `--new`, you are prompted
for a name. The name must start with a letter or digit and may use
letters, digits, dots, hyphens, underscores and slashes (a `/` becomes `-` in
the folder name).

- `--harness H`: the agent on workspace 1: `claude` (default), `omp`,
  `codex`, `pi` or any program. `$TWD_HARNESS` sets the default.
- `--shell S`: `zsh`, `irak` or `auto` (default): irak in `cognominal---rak`
  worktrees, zsh elsewhere. `$TWD_SHELL` sets the default.
- `--no-attach`: leave the session detached.
- `--new`: with no name, in a checkout: prompt for a new worktree instead of
  reopening the checkout.
- `--yes`: close the old sessions without asking.

### Reopening

Run with no name in a clone or a worktree, or given a branch already checked
out (in a worktree or in the clone itself), or a name for which
`~/wt/<repo>/<name>` exists, nothing new is created: that checkout is
reopened. After you confirm, the sessions open in it are renamed
`<name>-closing-<pid>`, a new session takes the old name and gets the four
workspaces, the clients showing the old sessions move to it, and the old
sessions are closed. What ran in them is lost: agents, unsaved nvim buffers.
Without `--harness`, the harness the old session ran on workspace 1 is
started again.

Run from a pane of the session being reopened, the closing happens in a
detached process, since closing a session kills what runs in it.

The repo is chosen the same way both times:

1. The repo of the directory you run it from (a pane's directory when run
   from a tuios pane). Inside a linked worktree, that is its main checkout.
2. Otherwise, every repo tuios knows: pane directories of every session, and
   the parent repo of every worktree session. One is used directly; with
   several, you pick one.

`tuios worktree new` then runs `git worktree add` (under
`~/wt/<repo>/<branch>`, that is `~/.local/share/tuios/worktrees`), creates the
session linked to the parent repo, and the new session appears under it in
the rail.

### Workspaces

- 1, the harness: `tuios start-agent H` in the worktree
- 2, `nvim`: `nvim .` (LazyVim)
- 3, `lg`: `lazygit`
- 4, `zsh` or `irak`: the session's first shell; for irak, `./rak` is typed
  into it, so leaving irak drops back to zsh

irak is the worktree's own `./rak` when it has a build (`rakudo-m` beside
it), else the one in `~/wt/cognominal---rak/rak`. Without either, workspace 4
stays zsh.

It ends focused on workspace 1. When run from inside a tuios pane
(`TUIOS_ENV` set), the current client is switched to the new session. Run
in another terminal, it attaches there (`exec tuios attach`). Run with no
terminal (SUPER + N), it switches an attached client, or opens `ghostty` on
the session, or prints the `tuios attach` command.

### Notes / gotchas

- The session and worktree are kept on failure: a pane is never silently
  closed; the warnings say what was not named or moved.
- The harness is given 60 s to report ready; if it does not (a trust
  question, say), the pane stays for you to answer.

## lss

List the Claude Code sessions that have a name, newest first, from every
project folder. `/resume` only shows the current folder's sessions and
cannot show only the named ones.

### Requirements

- `jq`

### Usage

```sh
lss [PATTERN]
```

Each line gives the date the session was last used, its name, its session
id and the folder it started in (with `~` for your home). With `PATTERN`,
only names that match it (`grep -i`) are listed. Resume one with
`cd FOLDER && claude --resume NAME`.

A session gets its name from `/rename` inside Claude or `claude -n NAME` at
start; the last rename wins.

### Notes / gotchas

- It reads the `custom-title` entries of `~/.claude/projects/*/*.jsonl`,
  an internal format Claude Code may change. Set `CLAUDE_PROJECTS_DIR` to
  read another folder.
