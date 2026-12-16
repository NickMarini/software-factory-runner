#!/bin/bash
# Create or refresh a project's workspace from the runner's template.
#   10-workspace.sh <slug> [owner-github-login]
# Runner-owned files (the crew's scripts, agents, skills, playbook, CLAUDE.md) are refreshed every time.
# Project-owned files (config.env, settings.json, notes/) are created once and never overwritten.
set -eu
. "$(cd "$(dirname "$0")/.." && pwd)/common.sh"
RUNNER="$(cd "$(dirname "$0")/../.." && pwd)"
SLUG="$1"; OWNER="${2:-}"
. "$SF_PROJECTS/$SLUG.env"   # NAME, SLUG, WORKSPACE
WS="$WORKSPACE"; T="$RUNNER/template"
mkdir -p "$WS"/{factory/bin,.claude/agents,.claude/skills,.runs/{briefs,logs},.work/wt,notes}

esc() { printf '%s' "$1" | sed 's/[&|\\]/\\&/g'; }  # make a value safe inside sed's replacement
E_NAME="$(esc "$NAME")"; E_WS="$(esc "$WS")"; E_OWNER="$(esc "${OWNER:-the owner}")"
render() {  # template -> file, filling in the project's name, command and folder
  sed -e "s|{{NAME}}|$E_NAME|g" -e "s|{{SLUG}}|$SLUG|g" -e "s|{{WORKSPACE}}|$E_WS|g" -e "s|{{OWNER}}|$E_OWNER|g" "$1" >"$2"
}

# Runner-owned: always refreshed.
render "$T/factory/bin/factory.sh" "$WS/factory/bin/$SLUG.sh"; chmod 755 "$WS/factory/bin/$SLUG.sh"
for f in "$T"/factory/bin/*.py; do cp "$f" "$WS/factory/bin/"; done
cp "$T/factory/bin/copilot-review.sh" "$WS/factory/bin/" && chmod 755 "$WS/factory/bin/copilot-review.sh"
mkdir -p "$WS/factory/bin/shim" && cp "$T"/factory/bin/shim/* "$WS/factory/bin/shim/" && chmod 755 "$WS"/factory/bin/shim/*
render "$T/factory/PLAYBOOK.md" "$WS/factory/PLAYBOOK.md"
render "$T/CLAUDE.md" "$WS/CLAUDE.md"; ln -sf CLAUDE.md "$WS/AGENTS.md"
for f in "$T"/.claude/agents/*.md; do render "$f" "$WS/.claude/agents/$(basename "$f")"; done
for d in "$T"/.claude/skills/*/; do
  n="$(basename "$d")"; mkdir -p "$WS/.claude/skills/$n"
  for f in "$d"*; do render "$f" "$WS/.claude/skills/$n/$(basename "$f")"; done
done

# Runner files from an older version that are no longer part of it (a renamed script would otherwise linger).
for f in "$WS"/factory/bin/*.py; do [ -e "$T/factory/bin/$(basename "$f")" ] || rm -f "$f"; done
rm -rf "$WS/factory/bin/__pycache__"

# Project-owned: created once, then only added to: new settings from a newer runner are added with their
# defaults, and the safety rules gain any new entries. Nothing the owner set is changed.
if [ ! -f "$WS/.claude/settings.json" ]; then render "$T/.claude/settings.json" "$WS/.claude/settings.json"
else python3 - "$T/.claude/settings.json" "$WS/.claude/settings.json" <<'EOF'
import json, sys
new, mine = json.load(open(sys.argv[1])), json.load(open(sys.argv[2]))
for k, v in new.items():
    mine.setdefault(k, v)
deny = mine.setdefault("permissions", {}).setdefault("deny", [])
deny += [d for d in new["permissions"]["deny"] if d not in deny]
servers = mine.setdefault("enabledMcpjsonServers", [])
servers += [s for s in new.get("enabledMcpjsonServers", []) if s not in servers]
open(sys.argv[2], "w").write(json.dumps(mine, indent=2) + "\n")
EOF
fi
if [ ! -f "$WS/factory/config.env" ]; then render "$T/factory/config.env" "$WS/factory/config.env"
else
  render "$T/factory/config.env" "$WS/factory/config.env.new"
  missing="$(grep -E '^[A-Z_]+=' "$WS/factory/config.env.new" | while IFS= read -r line; do
    grep -q "^${line%%=*}=" "$WS/factory/config.env" || printf '%s\n' "$line"; done)"
  [ -n "$missing" ] && printf '\n# Added by a runner update on %s (defaults; see the runner'"'"'s template for what they mean)\n%s\n' "$(date +%F)" "$missing" >>"$WS/factory/config.env"
  rm -f "$WS/factory/config.env.new"
fi
[ -n "$OWNER" ] && set_config "$WS/factory/config.env" OWNER_LOGIN "$OWNER"
if [ ! -f "$WS/notes/Home.md" ]; then
  cp -R "$T/notes/." "$WS/notes/"
  for f in $(find "$WS/notes" -name '*.md'); do render "$f" "$f.tmp" && mv "$f.tmp" "$f"; done
  git -C "$WS/notes" init -q -b main && git -C "$WS/notes" add -A && \
    git -C "$WS/notes" -c user.name="$NAME crew" -c user.email="crew@localhost" commit -q -m "Notes started" || true
fi
[ -f "$WS/.gitignore" ] || printf '.runs/\n.work/\nfactory/.venv/\n' >"$WS/.gitignore"

# The project's command: ~/.local/bin/<slug>
mkdir -p "$HOME/.local/bin"
printf '#!/bin/bash\n# %s: the crew command for %s (made by the Software Factory Runner)\nexec /bin/bash "%s/factory/bin/%s.sh" "$@"\n' \
  "$SLUG" "$NAME" "$WS" "$SLUG" >"$HOME/.local/bin/$SLUG"
chmod 755 "$HOME/.local/bin/$SLUG"
echo "workspace ready: $WS (command: $SLUG)"
