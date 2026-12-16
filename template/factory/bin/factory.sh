#!/bin/bash
# {{SLUG}}: the crew command for {{NAME}}. Type `{{SLUG}}` on its own for this list.
#
# Talking with the crew (each opens Claude in your project folder):
#   {{SLUG}} discuss          talk it over: Claude reads today's briefing, gives you a short summary and waits.
#                             It builds nothing unless you ask.
#   {{SLUG}} plan             a planning session: where the project stands, what's next, turned into GitHub issues
#                             you can prioritise (milestones = roll-out stages, P1/P2/P3 = priority).
#   {{SLUG}} kickoff          the first session: Claude interviews you about the project (or reads the docs and code
#                             you point it to), writes the project notes, then moves on to planning.
#   {{SLUG}} design [what]    a design review: real screens, 2-4 mock-ups to choose from, decisions written down
#                             and turned into tickets.
#   {{SLUG}} cto discuss      talk to the CTO about architecture, quality and big decisions.
#
# The crew working on its own:
#   {{SLUG}} run              the daily run (the schedule starts it): only when today's brief is labelled
#                             `approved`. Builds the planned tickets, reviews and merges them into `release`,
#                             updates the notes and code maps, and raises the next brief.
#   {{SLUG}} cto [focus]      a deep review by the CTO in the background (an hour or more): writes a report into
#                             notes/cto/ and raises issues. It changes no code.
#   {{SLUG}} brief [date]     raise the plan for a day (default: the next run day) as a [BRIEF] issue for you.
#   {{SLUG}} release          open (or refresh) the release pull request from `release` into `main` for you.
#
# Looking after it:
#   {{SLUG}} status           schedule, pause, what is running, the last runs
#   {{SLUG}} show-plan        print the plan for the next run days
#   {{SLUG}} pause | unpause  skip scheduled runs (a busy week, a usage limit) / start again
#   {{SLUG}} schedule [HH:MM] [days]   run every run day at that time (default from factory/config.env)
#   {{SLUG}} unschedule       stop the schedule
#   {{SLUG}} doctor           check that everything is in place, and say how to fix what isn't
#   {{SLUG}} update           get the newest runner and refresh the crew's files (your notes and settings stay)
#   {{SLUG}} gh <args>        run GitHub's `gh` as the crew's bot, e.g. `{{SLUG}} gh issue list -R <repo>`
#   {{SLUG}} logs             open the folder with the run logs
set -uo pipefail
WS="{{WORKSPACE}}"; SLUG="{{SLUG}}"
SF="$HOME/.software-factory"; PY="$SF/tools/py/bin/python"; BIN="$WS/factory/bin"; RUNS="$WS/.runs"
set -a; . "$WS/factory/config.env"; set +a
export WORKSPACE="$WS" NAME SLUG SF_SECRETS_DIR="$SF/secrets"
export PATH="$BIN/shim:$SF/tools/bin:$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
CLAUDE="${CLAUDE_BIN:-claude}"
LABEL="com.software-factory.$SLUG"; PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
PAUSE="$WS/.runs/paused"; LOCK="$RUNS/lock"
mkdir -p "$RUNS/logs" "$RUNS/briefs" "$WS/.work/wt"

note() { echo "$(date '+%F %T') $*" | tee -a "$RUNS/history.log"; }
crew() { "$PY" "$BIN/crew.py" "$@"; }
notify() { [ "$(uname -s)" = Darwin ] && osascript -e "display notification \"$1\" with title \"$NAME\"" 2>/dev/null; true; }
detach() { "$PY" -I -c 'import os,sys; os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' "$@"; }
headless_login() {  # scheduled runs use the long-lived key made during setup, so they work while you are away
  [ -s "$SF/secrets/claude-oauth-token" ] && CLAUDE_CODE_OAUTH_TOKEN="$(<"$SF/secrets/claude-oauth-token")" && export CLAUDE_CODE_OAUTH_TOKEN
}
take_lock() { mkdir "$1" 2>/dev/null && echo $$ >"$1/pid" && return 0
  local p; p="$(cat "$1/pid" 2>/dev/null)"; if [ -n "$p" ] && kill -0 "$p" 2>/dev/null; then return 1; fi
  rm -rf "$1"; mkdir "$1" 2>/dev/null && echo $$ >"$1/pid"; }
lock_pid() { local p; p="$(cat "$1/pid" 2>/dev/null)"; [ -n "$p" ] && kill -0 "$p" 2>/dev/null && echo "$p"; }
graphs() {  # refresh each repository's code map (code only: no AI usage)
  for r in $REPOS; do d="$WS/${r#*/}"; [ -d "$d/.git" ] || continue
    (cd "$d" && GRAPHIFY_BACKEND=off graphify update . >/dev/null 2>&1) && note "code map refreshed: ${r#*/}" || note "code map: ${r#*/} failed (carrying on)"
  done; }
start_claude() {  # interactive session in the project folder, acting on GitHub as the crew's bot
  cd "$WS" && exec "$CLAUDE" --model "$1" --permission-mode auto -n "$2" "$3"; }

case "${1:-}" in
  run)
    [ -e "$PAUSE" ] && { note "paused ($PAUSE): run skipped"; exit 0; }
    take_lock "$LOCK" || { note "another run is going: skipped"; exit 0; }
    trap 'rm -rf "$LOCK"' EXIT
    today="$(date +%F)"; next="$(crew next-run-day "$today")"
    gate="$(crew brief gate "$today" 2>>"$RUNS/history.log")" || gate='{"state":"missing"}'
    state="$(printf '%s' "$gate" | "$PY" -c 'import json,sys;print(json.load(sys.stdin)["state"])')"
    url="$(printf '%s' "$gate" | "$PY" -c 'import json,sys;print(json.load(sys.stdin).get("url",""))')"
    if [ "$state" != approved ]; then
      note "brief for $today is $state${url:+ ($url)}: no run today"
      [ -n "$url" ] && crew brief close "$today" "Not approved by the time the run was due, so nothing ran. The plan rolls to $next." >/dev/null
      crew brief raise "$next" >/dev/null && note "brief raised for $next"
      exit 0
    fi
    notes="$(printf '%s' "$gate" | "$PY" -c 'import json,sys;n=json.load(sys.stdin)["notes"];print("\n".join("- "+x.replace("\n"," ") for x in n) or "- none")')"
    ctx="$(crew context "$RUNS/briefs/context-$today.md")"; log="$RUNS/logs/run-$(date +%F-%H%M).log"
    summary="$RUNS/logs/summary-$today.md"; rm -f "$summary"
    headless_login
    note "run started: model $MODEL_BUILD, permission auto; log $log"
    prompt="Run today's crew routine for $NAME: follow .claude/skills/run-day/SKILL.md exactly.
Today is $today. Briefing: $ctx. The brief you are working from: $url.
The owner's notes on the brief (instructions for today):
$notes
Write your summary to $summary before you finish."
    # Headless mode stops background agents 10 minutes after the last turn unless told otherwise: allow 5 hours.
    CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=18000000 "$CLAUDE" -p "$prompt" --model "$MODEL_BUILD" --effort "${EFFORT:-medium}" \
      --permission-mode auto </dev/null >"$log" 2>&1 &
    cpid=$!
    command -v caffeinate >/dev/null && caffeinate -i -w "$cpid" &
    wait "$cpid"; rc=$?
    note "run finished (exit $rc)"
    graphs
    git -C "$WS/notes" add -A >/dev/null 2>&1 && git -C "$WS/notes" commit -qm "Run $today" >/dev/null 2>&1
    [ -s "$summary" ] || printf 'The run ended (exit %s) without writing a summary. Log on the Mac: %s\n' "$rc" "$log" >"$summary"
    crew brief close "$today" "$(cat "$summary")" >/dev/null && note "summary posted on $url"
    crew brief raise "$next" >/dev/null && note "brief raised for $next"
    if [ "$rc" != 0 ] || grep -qi 'needs you' "$summary"; then notify "The run needs you: see today's brief on GitHub"; fi
    exit $rc ;;
  discuss)
    ctx="$(crew context "$RUNS/briefs/context-$(date +%F).md")"
    start_claude "$MODEL_THINK" "$NAME discuss $(date +%F)" "Discussion mode for $NAME. Read $ctx, notes/Home.md and notes/Plan.md. Then give me a short briefing: what is due today, what is waiting for me (answered items first), what is open for review, and how the current milestone is going. Then wait for my questions. Don't build, merge or change issues unless I ask you to." ;;
  plan)
    start_claude "$MODEL_THINK" "$NAME plan $(date +%F)" "/plan-session" ;;
  kickoff)
    start_claude "$MODEL_THINK" "$NAME kickoff" "/kickoff" ;;
  design)
    start_claude "$MODEL_THINK" "$NAME design $(date +%F)" "/design-review ${*:2}" ;;
  cto)
    if [ "${2:-}" = discuss ]; then
      start_claude "$MODEL_THINK" "$NAME CTO" "Use the cto agent for this conversation: act as the CTO described in .claude/agents/cto.md. Read your latest report in notes/cto/ and the open issues labelled needs-you, give me a short list of what you'd raise with me, then wait for me."
    fi
    case "${2:-}" in -*|help) echo "usage: $SLUG cto [focus words] | $SLUG cto discuss" >&2; exit 2 ;; esac
    if p="$(lock_pid "$RUNS/cto.lock")"; then echo "The CTO is already reviewing (pid $p)." >&2; exit 1; fi
    log="$RUNS/logs/cto-$(date +%F-%H%M).log"
    detach /bin/bash "$0" _cto "$log" "${*:2}" </dev/null >>"$log" 2>&1 &
    echo "The CTO started reviewing in the background. It carries on if you close this window."
    echo "  follow it: tail -f $log"; echo "  its report lands in $WS/notes/cto/" ;;
  _cto)
    take_lock "$RUNS/cto.lock" || exit 1; trap 'rm -rf "$RUNS/cto.lock"' EXIT
    headless_login; mkdir -p "$WS/notes/cto"
    note "CTO review started (focus: ${3:-everything})"
    cd "$WS" && CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=18000000 "$CLAUDE" -p "Use the cto agent (.claude/agents/cto.md) for a full review$( [ -n "${3:-}" ] && echo ", focused on: $3"). Write the report to notes/cto/$(date +%F).md." \
      --model "$MODEL_THINK" --effort high --permission-mode auto </dev/null
    note "CTO review finished (exit $?)" ;;
  brief)
    day="${2:-$(crew next-run-day "$(date +%F)")}"
    crew brief raise "$day" ;;
  show-plan)
    crew plan ;;
  release)
    for r in $REPOS; do
      ahead="$(gh api "repos/$r/compare/main...release" --jq .ahead_by 2>/dev/null)" || { echo "$r: no release branch"; continue; }
      [ "${ahead:-0}" -gt 0 ] || { echo "$r: nothing new on release"; continue; }
      if url="$(gh pr list -R "$r" --base main --head release --json url --jq '.[0].url')" && [ -n "$url" ]; then echo "$r: release PR already open: $url"
      else gh pr create -R "$r" --base main --head release --title "Release $(date +%F)" \
        --body "Everything merged into \`release\` since the last release. **Your part:** check it on the test version, then approve this pull request and merge it. That puts it live." && note "release PR opened for $r"; fi
    done ;;
  status)
    if [ "$(uname -s)" = Darwin ] && launchctl print "gui/$(id -u)/$LABEL" >/dev/null 2>&1; then echo "schedule: on, at $RUN_TIME on days $RUN_DAYS (1 = Monday)"
    else echo "schedule: off ($SLUG schedule)"; fi
    [ -e "$PAUSE" ] && echo "paused: yes, since $(cat "$PAUSE") ($SLUG unpause)" || echo "paused: no"
    if p="$(lock_pid "$LOCK")"; then echo "daily run: going (pid $p)"; else echo "daily run: not running"; fi
    if p="$(lock_pid "$RUNS/cto.lock")"; then echo "CTO review: going (pid $p)"; else echo "CTO review: not running"; fi
    echo "last entries:"; tail -6 "$RUNS/history.log" 2>/dev/null | sed 's/^/  /' ;;
  pause)   date '+%F %T' >"$PAUSE"; echo "paused: scheduled runs are skipped until '$SLUG unpause'" ;;
  unpause) rm -f "$PAUSE"; echo "unpaused" ;;
  schedule)
    [ "$(uname -s)" = Darwin ] || { echo "Scheduling is written for macOS (launchd)."; exit 1; }
    t="${2:-$RUN_TIME}"; days="${3:-$RUN_DAYS}"
    h="${t%%:*}"; m="${t##*:}"; h=$((10#$h)); m=$((10#$m))
    entries=""
    for d in $(RUN_DAYS="$days" "$PY" -c 'import os;from itertools import chain
s=set()
for p in os.environ["RUN_DAYS"].split(","):
    a,_,b=p.partition("-"); s.update(range(int(a),int(b or a)+1))
print(" ".join(str(x%7) for x in sorted(s)))'); do
      entries="$entries<dict><key>Weekday</key><integer>$d</integer><key>Hour</key><integer>$h</integer><key>Minute</key><integer>$m</integer></dict>"
    done
    mkdir -p "$HOME/Library/LaunchAgents"
    cat >"$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$BIN/$SLUG.sh</string><string>run</string></array>
  <key>WorkingDirectory</key><string>$WS</string>
  <key>StartCalendarInterval</key><array>$entries</array>
  <key>StandardOutPath</key><string>$RUNS/schedule.log</string>
  <key>StandardErrorPath</key><string>$RUNS/schedule.log</string>
</dict></plist>
EOF
    plutil -lint "$PLIST" >/dev/null || { echo "could not write a valid schedule ($PLIST)"; exit 1; }
    launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
    launchctl bootstrap "gui/$(id -u)" "$PLIST"
    "$PY" - "$WS/factory/config.env" "$t" "$days" <<'EOF'
import re,sys
p,t,d=sys.argv[1:]; s=open(p).read()
for k,v in (("RUN_TIME",t),("RUN_DAYS",d)):
    s=re.sub(rf'^{k}=.*$', f'{k}="{v}"', s, flags=re.M) if re.search(rf'^{k}=', s, re.M) else s+f'{k}="{v}"\n'
open(p,"w").write(s)
EOF
    echo "scheduled: the crew runs at $t on days $days (1 = Monday). If the Mac is asleep then, it runs when it wakes." ;;
  unschedule)
    launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null; rm -f "$PLIST"; echo "schedule removed" ;;
  doctor)
    bad=0; chk() { if eval "$2" >/dev/null 2>&1; then echo "✔ $1"; else echo "✘ $1: $3"; bad=1; fi; }
    chk "Claude Code" "command -v '$CLAUDE'" "run setup.sh again"
    chk "the crew's Python" "[ -x '$PY' ]" "bash ~/.software-factory/runner/lib/steps/20-tools.sh"
    chk "graphify" "command -v graphify" "bash ~/.software-factory/runner/lib/steps/20-tools.sh"
    chk "key for scheduled runs" "[ -s '$SF/secrets/claude-oauth-token' ]" "run setup.sh again (step 5)"
    key="${GITHUB_APP_KEY/#\~/$HOME}"
    chk "GitHub App key" "[ -s '$key' ]" "docs/04-github-app.md (step 3)"
    chk "GitHub App works" "'$PY' '$BIN/app_token.py' token" "check the GITHUB_APP_ settings in factory/config.env (docs/04-github-app.md)"
    case "${REVIEWER:-none}" in
      app) chk "reviewer App works" "'$PY' '$BIN/app_token.py' token --as reviewer" "docs/04-github-app.md (reviewer App)" ;;
      copilot) chk "Copilot signed in" "env -u GH_TOKEN -u GITHUB_TOKEN copilot -p 'Reply: ok' -s --no-ask-user" "type copilot, then /login" ;;
      *) echo "· second reviewer: none (docs/07-optional-extras.md)" ;;
    esac
    for r in $REPOS; do chk "repository ${r#*/} cloned" "[ -d '$WS/${r#*/}/.git' ]" "bash ~/.software-factory/runner/lib/steps/50-repos.sh $SLUG"; done
    chk "schedule" "launchctl print gui/$(id -u)/$LABEL" "$SLUG schedule"
    exit $bad ;;
  update)
    git -C "$SF/runner" pull -q --ff-only || { echo "Could not update the runner (no internet, or a local change in $SF/runner)."; exit 1; }
    bash "$SF/runner/lib/steps/10-workspace.sh" "$SLUG" && echo "updated: the crew's files are refreshed; your notes and settings are unchanged" ;;
  gh) shift; exec gh "$@" ;;
  logs) open "$RUNS/logs" 2>/dev/null || echo "$RUNS/logs" ;;
  *) sed -n '2,38p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
