#!/bin/bash
# Install the crew's core skills as Claude Code plugins for this project only (project scope: they are written to
# <workspace>/.claude/settings.json, so they load when Claude runs in the project folder and nowhere else).
#   30-skills.sh <slug>
# What each one does, in plain words: docs/03-skills.md.
set -u
. "$(cd "$(dirname "$0")/.." && pwd)/common.sh"
SLUG="$1"; . "$SF_PROJECTS/$SLUG.env"; cd "$WORKSPACE"
export PATH="$SF_TOOLS/bin:$PATH"

# marketplace repository | plugin@marketplace
CORE="mattpocock/skills|mattpocock-skills@mattpocock
anthropics/skills|document-skills@anthropic-agent-skills
anthropics/skills|example-skills@anthropic-agent-skills
multica-ai/andrej-karpathy-skills|andrej-karpathy-skills@karpathy-skills
Graphify-Labs/graphify|graphify@graphify
upstash/context7|context7@context7-marketplace
pbakaus/impeccable|impeccable@impeccable
Leonxlnx/taste-skill|taste-skill@taste-skill
blader/humanizer|humanizer@humanizer"

failed=""
added=""
while IFS='|' read -r repo plugin; do
  case " $added " in *" $repo "*) ;; *) claude plugin marketplace add "$repo" >/dev/null 2>&1; added="$added $repo" ;; esac
  if claude plugin install "$plugin" --scope project >/dev/null 2>&1 || claude plugin list 2>/dev/null | grep -q "${plugin%@*}"; then
    ok "$plugin"
  else warn "$plugin did not install"; failed="$failed $plugin"; fi
done <<EOF
$CORE
EOF

# Playwright: lets the crew open your app in a real browser, click through it and take screenshots.
if claude mcp list 2>/dev/null | grep -q '^playwright'; then ok "playwright browser (already added)"
else claude mcp add --scope project playwright -- "$SF_TOOLS/bin/npx" -y @playwright/mcp@latest >/dev/null 2>&1 \
  && ok "playwright browser" || { warn "playwright browser did not install"; failed="$failed playwright"; }
fi

if [ -n "$failed" ]; then echo "not installed:$failed (run this step again; the rest are fine)"; exit 1; fi
echo "skills ready (they load the next time Claude starts in $WORKSPACE)"
