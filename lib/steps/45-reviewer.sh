#!/bin/bash
# The optional second reviewer (the owner's choice; docs/04-github-app.md and docs/07-optional-extras.md).
#   45-reviewer.sh <slug> none
#   45-reviewer.sh <slug> app <reviewer-app-id> [path to its downloaded .pem]
#   45-reviewer.sh <slug> copilot
set -eu
. "$(cd "$(dirname "$0")/.." && pwd)/common.sh"
SLUG="$1"; MODE="${2:-}"
. "$SF_PROJECTS/$SLUG.env"; CFG="$WORKSPACE/factory/config.env"
case "$MODE" in
  none)
    set_config "$CFG" REVIEWER none; ok "second reviewer: none (the crew's reviewer posts verdict comments)" ;;
  app)
    APP_ID="${3:-}"; PEM="${4:-}"
    case "$APP_ID" in ''|*[!0-9]*) fail "The reviewer App's ID is a number, shown near the top of its settings page." ;; esac
    DEST="$SF_SECRETS/$SLUG"; mkdir -p "$DEST"; chmod 700 "$SF_SECRETS" "$DEST"
    [ -n "$PEM" ] || PEM="$(ls -t "$HOME"/Downloads/*.private-key.pem 2>/dev/null | head -1 || true)"
    if [ -n "$PEM" ] && [ -f "$PEM" ]; then mv "$PEM" "$DEST/reviewer.pem"; chmod 600 "$DEST/reviewer.pem"; ok "reviewer key moved to $DEST/reviewer.pem"
    elif [ -s "$DEST/reviewer.pem" ]; then ok "reviewer key already in place"
    else fail "No private key found in Downloads. On the reviewer App's page: 'Generate a private key', then run this again."; fi
    set_config "$CFG" REVIEWER_APP_ID "$APP_ID"; set_config "$CFG" REVIEWER_APP_KEY "$DEST/reviewer.pem"
    set -a; . "$CFG"; set +a; export SF_SECRETS_DIR="$SF_SECRETS"
    PY="$SF_TOOLS/py/bin/python"; T="$WORKSPACE/factory/bin/app_token.py"
    out="$("$PY" "$T" check --as reviewer)" || fail "The reviewer App check failed: $out"
    echo "$out"
    iid="$(printf '%s\n' "$out" | sed -n 's/^Installation: //p')"; [ -n "$iid" ] && set_config "$CFG" REVIEWER_APP_INSTALLATION_ID "$iid"
    who="$("$PY" "$T" whoami --as reviewer)"; set_config "$CFG" REVIEWER_BOT_LOGIN "$who"
    [ "$who" != "${BOT_LOGIN:-}" ] || fail "The reviewer App is the same as the crew's App. It must be a second, separate App."
    set_config "$CFG" REVIEWER app; ok "second reviewer: the reviewer App ($who)" ;;
  copilot)
    if ! have copilot; then brew install copilot-cli >/dev/null && ok "Copilot CLI installed" || fail "Could not install the Copilot CLI."; fi
    ln -sf "$(command -v copilot)" "$SF_TOOLS/bin/copilot"
    if env -u GH_TOKEN -u GITHUB_TOKEN copilot -p "Reply with the single word: ready" -s --no-ask-user >/dev/null 2>&1; then
      set_config "$CFG" REVIEWER copilot; ok "second reviewer: Copilot"
    else
      fail "Copilot isn't signed in yet. In Terminal, type: copilot   then type /login and follow the steps, then /exit, and run this again."
    fi ;;
  *) fail "usage: 45-reviewer.sh <slug> none | app <app-id> [pem] | copilot" ;;
esac
