#!/bin/bash
# Claude Code status line, segments with nothing to say are left out:
#   clinic | main ✓ ↑1 ↓2 | 84k/1M | 2h24m 24% ▀▀▀░░░░░ 42% Sat 11PM | Opus 5.5 xhigh | 🤖 agent | style | 💾 95%
# The rate-limit bar stacks two bars in one row: top half = 5-hour window, bottom half = 7-day window.
# When the API reports only one window (verified Ultra has no 5-hour window) it is a single ▬ bar
# centred on the text line (the stacked bar uses half blocks instead).
# Input fields: https://code.claude.com/docs/en/statusline#available-data

RESET=$'\033[0m' DIM=$'\033[2m' RED=$'\033[31m' GREEN=$'\033[32m' YELLOW=$'\033[33m'
MAGENTA=$'\033[35m' CYAN=$'\033[36m'

# ── Read the session JSON in one jq call; @sh quotes every value, so eval is safe ──
eval "$(jq -r '
  def pct: if . == null then "" else round end;
  @sh "dir=\(.workspace.current_dir // "")",
  @sh "project=\(.workspace.project_dir // "")",
  @sh "model=\(.model.display_name // "")",
  @sh "effort=\(.effort.level // "")",
  @sh "agent=\(.agent.name // "")",
  @sh "style=\(.output_style.name // "")",
  @sh "ctx_tokens=\(.context_window.total_input_tokens // 0)",
  @sh "ctx_size=\(.context_window.context_window_size // 0)",
  @sh "ctx_pct=\(.context_window.used_percentage | pct)",
  @sh "five_pct=\(.rate_limits.five_hour.used_percentage | pct)",
  @sh "five_reset=\(.rate_limits.five_hour.resets_at // "")",
  @sh "week_pct=\(.rate_limits.seven_day.used_percentage | pct)",
  @sh "week_reset=\(.rate_limits.seven_day.resets_at // "")",
  @sh "cache_pct=\(.prompt_cache.hit_ratio | if . == null then "" else . * 100 | round end)"
')"

# ── Helpers ──
level() {  # percent used → 256-colour index: green, yellow from 50, red from 80
  if   (( ${1:-0} >= 80 )); then echo 196
  elif (( ${1:-0} >= 50 )); then echo 226
  else echo 40; fi
}

color() {  # percent used → foreground colour escape
  printf '\033[38;5;%sm' "$(level "$1")"
}

short() {  # 84000 → 84k, 1000000 → 1M
  if   (( $1 >= 1000000 )); then echo "$(( $1 / 1000000 ))M"
  elif (( $1 >= 1000 ));    then echo "$(( $1 / 1000 ))k"
  else echo "$1"; fi
}

until_reset() {  # epoch → "2h24m" within a day, else "Sat 11PM"; nothing when absent
  [ -n "$1" ] || return
  local s=$(( $1 - $(date +%s) ))
  if   (( s < 3600 ));  then echo "$(( s / 60 ))m"
  elif (( s < 86400 )); then echo "$(( s / 3600 ))h$(( s / 60 % 60 ))m"
  else date -r "$1" '+%a %-I%p' 2>/dev/null || date -d "@$1" '+%a %-I%p'; fi
}

bars() {  # 5h %, 7d % → 8 half-block cells; each cell's top half is 5h, bottom half 7d
  local top=$(( ($1 * 8 + 50) / 100 )) bottom=$(( ($2 * 8 + 50) / 100 ))
  local top_c bottom_c out="" i t b
  top_c=$(level "$1") bottom_c=$(level "$2")
  for (( i = 0; i < 8; i++ )); do
    if (( i >= top && i >= bottom )); then
      out+=$'\033[38;5;238m\033[48;5;236m░'  # both empty
      continue
    fi
    t=236 b=236  # dark grey track for an empty half
    (( i < top ))    && t=$top_c
    (( i < bottom )) && b=$bottom_c
    out+=$'\033[38;5;'"$t"$'m\033[48;5;'"$b"'m▀'
  done
  printf %s "$out$RESET"
}

bar() {  # one window % → 8 ▬ cells, vertically centred like the text: coloured when used, dark grey when empty
  local filled=$(( ($1 * 8 + 50) / 100 )) c out="" i
  c=$(level "$1")
  for (( i = 0; i < 8; i++ )); do
    if (( i < filled )); then out+=$'\033[38;5;'"$c"$'m▬'
    else out+=$'\033[38;5;236m▬'; fi
  done
  printf %s "$out$RESET"
}

out=""
add() {  # color, text; empty text adds nothing
  [ -n "$2" ] && out+="${out:+$DIM | $RESET}$1$2$RESET"
}

# ── Git: one call gives the branch, ahead/behind and whether the tree is dirty ──
branch="" ahead=0 behind=0 dirty=""
while IFS= read -r line; do
  case "$line" in
    "# branch.head "*) branch=${line#"# branch.head "} ;;
    "# branch.ab "*)   read -r _ _ ahead behind <<< "$line" ;;  # "# branch.ab +1 -2"
    "#"*)              ;;
    *)                 dirty=1 ;;
  esac
done < <(git -C "$dir" --no-optional-locks status --porcelain=v2 --branch 2>/dev/null)
ahead=${ahead#+} behind=${behind#-}

git_seg=""
if [ -n "$branch" ]; then
  if [ -n "$dirty" ]; then git_seg="$branch ${YELLOW}✗$RESET"; else git_seg="$branch ${GREEN}✓$RESET"; fi
  (( ahead > 0 ))  && git_seg+=" ${CYAN}↑$ahead$RESET"
  (( behind > 0 )) && git_seg+=" ${MAGENTA}↓$behind$RESET"
fi

# ── Context: tokens in the window / window size, colored by percent used ──
ctx_seg=""
[ -n "$ctx_pct" ] && (( ctx_size > 0 )) && ctx_seg="$(short "$ctx_tokens")/$(short "$ctx_size")"

# ── Rate limits: "2h24m 24% ▀▀▀░░░░░ 42% Sat 11PM", 5h on the left, 7d on the right ──
# Each window is optional (Claude Code leaves out one that doesn't apply), so show only the ones present.
limits=""
if [ -n "$five_pct$week_pct" ]; then
  if [ -n "$five_pct" ] && [ -n "$week_pct" ]; then limits=$(bars "$five_pct" "$week_pct")
  else limits=$(bar "${five_pct:-$week_pct}"); fi
  [ -n "$five_pct" ] && limits="$DIM$(until_reset "$five_reset")$RESET $(color "$five_pct")$five_pct%$RESET $limits"
  [ -n "$week_pct" ] && limits+=" $(color "$week_pct")$week_pct%$RESET $DIM$(until_reset "$week_reset")"
fi

# Background jobs and FleetView sessions run as the default agent "claude"; name only another one.
[ "$agent" = claude ] && agent=""
[ "$style" = default ] && style=""

add "$YELLOW" "${project##*/}"
add "" "$git_seg"
add "$(color "$ctx_pct")" "$ctx_seg"
add "" "$limits"
add "$CYAN" "$model${effort:+ $RESET$DIM$effort}"
add "$MAGENTA" "${agent:+🤖 $agent}"
add "$MAGENTA" "$style"
add "$DIM" "${cache_pct:+💾 $cache_pct%}"

printf '%s\n' "$out"
