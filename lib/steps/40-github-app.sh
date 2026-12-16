#!/bin/bash
# Put the crew's GitHub App in place and prove it works.
#   40-github-app.sh <slug> <app-id> [path to the downloaded .pem]
# The private key is moved (not copied) out of Downloads into ~/.software-factory/secrets/<slug>/, readable only
# by you; the crew's agents are denied reading that folder. Walk-through: docs/04-github-app.md.
set -eu
. "$(cd "$(dirname "$0")/.." && pwd)/common.sh"
SLUG="$1"; APP_ID="$2"; PEM="${3:-}"
. "$SF_PROJECTS/$SLUG.env"; CFG="$WORKSPACE/factory/config.env"
case "$APP_ID" in ''|*[!0-9]*) fail "The App ID is a number, shown near the top of the App's settings page." ;; esac
DEST="$SF_SECRETS/$SLUG"; mkdir -p "$DEST"; chmod 700 "$SF_SECRETS" "$DEST"
if [ -z "$PEM" ]; then PEM="$(ls -t "$HOME"/Downloads/*.private-key.pem 2>/dev/null | head -1 || true)"; fi
if [ -n "$PEM" ] && [ -f "$PEM" ]; then
  mv "$PEM" "$DEST/app.pem"; chmod 600 "$DEST/app.pem"; ok "private key moved to $DEST/app.pem"
elif [ -s "$DEST/app.pem" ]; then ok "private key already in place"
else fail "No private key found in Downloads. On the App's page: 'Generate a private key', then run this again."; fi
set_config "$CFG" GITHUB_APP_ID "$APP_ID"
set_config "$CFG" GITHUB_APP_KEY "$DEST/app.pem"
set -a; . "$CFG"; set +a; export SF_SECRETS_DIR="$SF_SECRETS"
PY="$SF_TOOLS/py/bin/python"; T="$WORKSPACE/factory/bin/app_token.py"
out="$("$PY" "$T" check)" || fail "The App check failed: $out"
echo "$out"
iid="$(printf '%s\n' "$out" | sed -n 's/^Installation: //p')"
[ -n "$iid" ] && set_config "$CFG" GITHUB_APP_INSTALLATION_ID "$iid"
set_config "$CFG" BOT_LOGIN "$("$PY" "$T" whoami)"
ok "GitHub App ready"
