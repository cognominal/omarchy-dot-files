#!/usr/bin/env bash
# Claude Code status line, styled after pi's footer:
#   model > repo > branch *modified ?untracked > context% > window
#     > 5h session usage (reset time) > weekly usage (reset day)
#
# Claude Code runs this script (configured as `statusLine` in
# ~/.claude/settings.json) whenever it redraws, passing the session state as
# JSON on stdin. Whatever the script prints becomes the status line.
# Test it by hand:
#   echo '{"model":{"display_name":"Opus"},"workspace":{"current_dir":"'$PWD'"}}' \
#     | bash ~/.claude/statusline.sh

# Read the whole JSON payload once.
input=$(cat)

# j FILTER — print a jq field from the payload, or nothing if it's
# missing/null (`// empty`), so absent fields simply hide their segment.
j() { jq -r "$1 // empty" <<<"$input" 2>/dev/null; }

# --- Session fields ---------------------------------------------------------
model=$(j '.model.display_name')                  # e.g. "Opus 5.5"
dir=$(j '.workspace.current_dir')                 # where Claude is working
[ -z "$dir" ] && dir=$(j '.cwd')                  # older payload name
[ -z "$dir" ] && dir=$PWD                         # last resort
used=$(j '.context_window.used_percentage')       # context used, 0-100
size=$(j '.context_window.context_window_size')   # window size in tokens
# Plan usage limits (only sent for subscription plans): percent used and the
# Unix time when each window resets.
s_used=$(j '.rate_limits.five_hour.used_percentage')   # current 5-hour session
s_reset=$(j '.rate_limits.five_hour.resets_at')
w_used=$(j '.rate_limits.seven_day.used_percentage')   # rolling week
w_reset=$(j '.rate_limits.seven_day.resets_at')

# --- Styling ----------------------------------------------------------------
# ANSI colours ($'...' makes bash expand \e into a real escape character).
blue=$'\e[34m'; mag=$'\e[35m'; yel=$'\e[33m'; grn=$'\e[32m'; cyn=$'\e[36m'
dim=$'\e[2m'; rst=$'\e[0m'
sep=" ${dim}>${rst} "                             # dimmed separator between segments

# --- Model segment (always shown) -------------------------------------------
out="${blue}◕ ${model:-Claude}${rst}"

# --- Repo and git segments --------------------------------------------------
if top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null); then
    # In a linked worktree, --show-toplevel is the worktree folder (e.g.
    # "agent-walk-rak-branch"). The common .git dir belongs to the main
    # checkout, so its parent gives the real repo name instead.
    common=$(git -C "$dir" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
    repo=$(basename "${common%/.git}")
    # Fall back to the worktree folder for bare repos or odd layouts.
    [ "$repo" = ".git" ] || [ -z "$repo" ] && repo=$(basename "$top")
    out+="${sep}${mag}⑂ ${repo}${rst}"

    # Branch name, or the short commit hash on a detached HEAD.
    branch=$(git -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null \
             || git -C "$dir" rev-parse --short HEAD 2>/dev/null)

    # Count changes from porcelain output: lines starting with "??" are
    # untracked files, every other line is a modified/staged/deleted file.
    # --no-optional-locks keeps this read-only check from taking git's index
    # lock, so it never collides with git commands Claude is running.
    st=$(git -C "$dir" --no-optional-locks status --porcelain 2>/dev/null)
    mod=$(grep -c '^[^?]' <<<"$st")
    unt=$(grep -c '^??' <<<"$st")

    # U+E0A0 is the Nerd Font / Powerline branch glyph (written as an escape
    # so it survives editors without the font); counts only when non-zero.
    branch_icon=$'\ue0a0'
    git_part="${yel}${branch_icon} ${branch}"
    [ "$mod" -gt 0 ] && git_part+=" *${mod}"
    [ "$unt" -gt 0 ] && git_part+=" ?${unt}"
    out+="${sep}${git_part}${rst}"
else
    # Not in a git repo: just show the directory name.
    out+="${sep}${mag}$(basename "$dir")${rst}"
fi

# --- Context segments: percent used, then window size -----------------------
if [ -n "$used" ]; then
    out+="${sep}${cyn}$(printf '%.0f' "$used")%${rst}"
fi
if [ -n "$size" ]; then
    # Abbreviate the window size: 1000000 -> 1M, 200000 -> 200k.
    if [ "$size" -ge 1000000 ]; then w="$((size / 1000000))M"; else w="$((size / 1000))k"; fi
    out+="${sep}${dim}${w}${rst}"
fi

# --- Usage segments: 5h 7% ↻03:30 > wk 1% ↻Sat -------------------------------
# pct_color PERCENT — green below 50%, yellow below 80%, red from 80%.
pct_color() {
    if [ "$1" -ge 80 ]; then printf '%s' $'\e[31m'
    elif [ "$1" -ge 50 ]; then printf '%s' "$yel"
    else printf '%s' "$grn"; fi
}
if [ -n "$s_used" ]; then
    p=$(printf '%.0f' "$s_used")
    seg="$(pct_color "$p")5h ${p}%"
    # Session resets within hours, so show the local time of day.
    [ -n "$s_reset" ] && seg+=" ${dim}↻$(date -d "@$s_reset" +%H:%M)"
    out+="${sep}${seg}${rst}"
fi
if [ -n "$w_used" ]; then
    p=$(printf '%.0f' "$w_used")
    seg="$(pct_color "$p")wk ${p}%"
    # The week resets within days, so show the weekday and time.
    [ -n "$w_reset" ] && seg+=" ${dim}↻$(date -d "@$w_reset" '+%a %H:%M')"
    out+="${sep}${seg}${rst}"
fi

# No trailing newline: the status line is a single line.
printf '%s' "$out"
