#!/bin/bash
# Clone (or adopt) the project's repositories inside the workspace and prepare them for the crew.
#   50-repos.sh <slug>          uses REPOS from factory/config.env, e.g. "you/bloom-web you/bloom-api"
# For each repository: clone it through the crew's App (or use the folder already there), commit as the crew's
# bot inside that folder, push through the App's token, make the `release` branch when it is missing, create the
# crew's labels, and keep the code-map folder out of git.
set -eu
. "$(cd "$(dirname "$0")/.." && pwd)/common.sh"
SLUG="$1"; . "$SF_PROJECTS/$SLUG.env"; WS="$WORKSPACE"
set -a; . "$WS/factory/config.env"; set +a
export PATH="$WS/factory/bin/shim:$SF_TOOLS/bin:$PATH" SF_SECRETS_DIR="$SF_SECRETS"
[ -n "${REPOS:-}" ] || fail "No repositories listed: set REPOS in $WS/factory/config.env."
BOT="${BOT_LOGIN:-crew[bot]}"
BOT_ID="$(gh api "users/${BOT}" --jq .id 2>/dev/null || echo 0)"
for r in $REPOS; do
  d="$WS/${r#*/}"
  if [ -d "$d/.git" ]; then ok "${r#*/}: already here"
  else git -c credential.helper= -c "credential.helper=!$WS/factory/bin/shim/gh auth git-credential" \
      clone -q "https://github.com/$r.git" "$d" && ok "${r#*/}: cloned"; fi
  git -C "$d" config user.name "$BOT"
  git -C "$d" config user.email "${BOT_ID}+${BOT}@users.noreply.github.com"
  git -C "$d" config credential.https://github.com.helper ""
  git -C "$d" config --add credential.https://github.com.helper "!$WS/factory/bin/shim/gh auth git-credential"
  grep -qx 'graphify-out/' "$d/.git/info/exclude" 2>/dev/null || echo 'graphify-out/' >>"$d/.git/info/exclude"
  def="$(gh repo view "$r" --json defaultBranchRef --jq .defaultBranchRef.name)"
  if ! gh api "repos/$r/branches/release" >/dev/null 2>&1; then
    sha="$(gh api "repos/$r/git/ref/heads/$def" --jq .object.sha 2>/dev/null || true)"
    if [ -n "$sha" ]; then gh api -X POST "repos/$r/git/refs" -f ref=refs/heads/release -f sha="$sha" >/dev/null && ok "${r#*/}: release branch made from $def"
    else warn "${r#*/}: empty repository; the release branch is made after the first commit"; fi
  fi
  [ "$def" = main ] || warn "${r#*/}: its main branch is called '$def'. The crew treats '$def' as live; tell Claude if that is wrong."
done
"$SF_TOOLS/py/bin/python" "$WS/factory/bin/crew.py" labels
for r in $REPOS; do (cd "$WS/${r#*/}" && GRAPHIFY_BACKEND=off graphify update . >/dev/null 2>&1) && ok "${r#*/}: code map made" || warn "${r#*/}: code map not made (the crew retries after each run)"; done
