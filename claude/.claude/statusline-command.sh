#!/usr/bin/env bash
# Claude Code status line script
# Displays: git branch | model | context usage | rate limits (if available)

input=$(cat)

# --- Git branch ---
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
git_branch=""
if [ -n "$cwd" ]; then
  git_branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
fi

# --- Model ---
model=$(echo "$input" | jq -r '.model.display_name // empty')

# --- Context usage ---
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
remaining_pct=$(echo "$input" | jq -r '.context_window.remaining_percentage // empty')

# --- Rate limits ---
five_hour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

# --- Build output ---
parts=()

if [ -n "$git_branch" ]; then
  parts+=("$(printf '\033[0;36m %s\033[0m' "$git_branch")")
fi

if [ -n "$model" ]; then
  parts+=("$(printf '\033[0;35m%s\033[0m' "$model")")
fi

if [ -n "$used_pct" ] && [ -n "$remaining_pct" ]; then
  used_int=$(printf '%.0f' "$used_pct")
  remaining_int=$(printf '%.0f' "$remaining_pct")
  if [ "$used_int" -ge 80 ]; then
    color='\033[0;31m'   # red
  elif [ "$used_int" -ge 50 ]; then
    color='\033[0;33m'   # yellow
  else
    color='\033[0;32m'   # green
  fi
  parts+=("$(printf "${color}ctx: %s%% used / %s%% left\033[0m" "$used_int" "$remaining_int")")
fi

rate_parts=()
if [ -n "$five_hour" ]; then
  rate_parts+=("5h:$(printf '%.0f' "$five_hour")%")
fi
if [ -n "$seven_day" ]; then
  rate_parts+=("7d:$(printf '%.0f' "$seven_day")%")
fi
if [ "${#rate_parts[@]}" -gt 0 ]; then
  parts+=("$(printf '\033[0;33mlimits: %s\033[0m' "$(IFS=' '; echo "${rate_parts[*]}")")")
fi

# Join with separator
sep="$(printf '\033[0;90m | \033[0m')"
output=""
for i in "${!parts[@]}"; do
  if [ "$i" -eq 0 ]; then
    output="${parts[$i]}"
  else
    output="${output}${sep}${parts[$i]}"
  fi
done

printf "%s" "$output"
