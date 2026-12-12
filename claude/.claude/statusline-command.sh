#!/usr/bin/env bash
# Claude Code status line
# Format: <model> (<effort>) | ctx:<pct>% |  <branch> | <dir (last 2 parts)>

input=$(cat)

# Directory: truncate to last 2 parts
cwd=$(echo "$input" | jq -r '.cwd')
# Replace $HOME with ~
cwd_display="${cwd/#$HOME/\~}"
# Truncate to last 2 path segments
IFS='/' read -ra parts <<< "$cwd_display"
count=${#parts[@]}
if [ "$count" -le 2 ]; then
  dir="$cwd_display"
else
  dir="${parts[$((count-2))]}/${parts[$((count-1))]}"
fi

# Git branch: always prefer live HEAD over the harness-supplied field,
# which goes stale if the branch is switched inside an existing worktree/session.
branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
if [ -z "$branch" ]; then
  branch=$(echo "$input" | jq -r '.worktree.branch // .workspace.git_worktree // empty')
fi

# Model display name
model=$(echo "$input" | jq -r '.model.display_name')

# Effort level (only present when the current model supports reasoning effort)
effort=$(echo "$input" | jq -r '.effort.level // empty')

# Context remaining (only shown after first message)
remaining=$(echo "$input" | jq -r '.context_window.remaining_percentage // empty')

# Assemble output: model (effort) -> ctx -> branch -> dir
out="$model"

if [ -n "$effort" ]; then
  out="$out ($effort)"
fi

if [ -n "$remaining" ]; then
  out="$out | ctx:$(printf '%.0f' "$remaining")%"
fi

if [ -n "$branch" ]; then
  out="$out |  $branch"
fi

out="$out | $dir"

echo "$out"
