#!/bin/bash
# A second opinion from GitHub Copilot on one pull request (REVIEWER="copilot" in factory/config.env).
#   copilot-review.sh <owner/repo> <pr-number>
# Copilot reads the diff and the ticket and answers with findings; the crew's bot posts them on the pull request
# as a comment headed "Copilot review". The crew's reviewer weighs them; Copilot advises, it doesn't decide.
# Copilot runs on the owner's own Copilot plan (signed in once with `copilot` then /login), so the crew's App
# token is removed from its environment.
set -uo pipefail
repo="$1"; n="$2"
command -v copilot >/dev/null || { echo "copilot is not installed (REVIEWER=copilot): see docs/07-optional-extras.md" >&2; exit 1; }
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
gh pr view "$n" -R "$repo" --json title,body,headRefOid >"$tmp/pr.json" || exit 1
gh pr diff "$n" -R "$repo" >"$tmp/diff" || exit 1
sha="$("$HOME/.software-factory/tools/py/bin/python" -c 'import json,sys;print(json.load(open(sys.argv[1]))["headRefOid"])' "$tmp/pr.json" 2>/dev/null)"
prompt="Review this pull request diff (on standard input) as a careful senior engineer. Its description: $("$HOME/.software-factory/tools/py/bin/python" -c 'import json,sys;d=json.load(open(sys.argv[1]));print(d["title"]+" -- "+(d["body"] or "")[:1500])' "$tmp/pr.json").
List only real problems: bugs, security, data loss, missing tests, behaviour that doesn't match the description. For each: severity (blocker, should fix, nit), file and line, what is wrong and what to do. If there are none, say 'No problems found.' Be brief."
out="$(env -u GH_TOKEN -u GITHUB_TOKEN copilot -p "$prompt" -s --no-ask-user --no-custom-instructions <"$tmp/diff" 2>"$tmp/err")" \
  || { echo "copilot failed: $(head -3 "$tmp/err")" >&2; exit 1; }
printf '### Copilot review (second opinion) for %s\n\n%s\n' "${sha:-the latest commit}" "$out" >"$tmp/body"
gh pr comment "$n" -R "$repo" --body-file "$tmp/body" >/dev/null && echo "posted Copilot's review on $repo#$n"
