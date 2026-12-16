#!/bin/bash
# Software Factory Runner: the one setup script.
#
#   bash setup.sh            set up a new project (or carry on with one that was half set up)
#
# Part 1 (this script) does what needs you at the keyboard: your Claude subscription, your project's name and
# folder, the Mac tools that need your password, and the sign-ins. Part 2 hands over to Claude, which asks you
# about your repositories and sets up the crew, the skills, GitHub, the notes and the schedule, explaining each step.
#
# Safe to run again: every step checks what is already there and skips it.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
. "$HERE/lib/common.sh"
RUNNER_REPO="${SF_RUNNER_REPO:-NickMarini/software-factory-runner}"

clear 2>/dev/null || true
cat <<EOF
${B}Software Factory Runner${N}

This sets up a crew of Claude agents that build your software the careful way: every change on its own branch,
reviewed before it is merged, released in steps you approve, with notes kept up to date as they go.

It takes about an hour the first time. You will:
  1. get a Claude subscription (Claude itself runs the rest of the setup, so this comes first);
  2. name your project and choose its folder;
  3. install a few Mac tools (you type your Mac password once, here; the agents never get it);
  4. sign in to GitHub and Claude;
  5. carry on in a conversation with Claude, which asks you about your repositories and your project.

You can stop at any point and run ${B}bash setup.sh${N} again later: it picks up where you left off.
EOF
[ "$(uname -s)" = Darwin ] || { warn "This script is written for macOS. It may not work on $(uname -s)."; confirm "Carry on anyway?" || exit 1; }
confirm "Ready to start?" || exit 0

# ---------------------------------------------------------------------------------------------------------------
title "Step 1 of 6: a Claude subscription"
cat <<EOF
The crew runs on Claude Code, which comes with a paid Claude subscription. You need one before anything else,
because Claude runs the rest of this setup with you.

  ${B}Pro${N}  - the place to start. Enough for setup, planning, discussions and a small daily run
         (a few tickets a day). When you hit the limit, Claude tells you and the limit resets after a few hours.
  ${B}Max${N}  - several times Pro's usage. Worth it if you want the crew to build every day on larger projects,
         or if you keep hitting Pro's limits. You can upgrade later at any time; nothing here changes.

Which one is your call. You can start on Pro and move up if you need to.
EOF
if confirm "Do you already have an active Claude Pro or Max subscription?"; then ok "Subscription: yes"
else
  say "Opening claude.ai in your browser. Sign in (or create an account), then choose a plan."
  open "https://claude.ai/upgrade" 2>/dev/null || say "Go to https://claude.ai/upgrade"
  until confirm "Is your subscription active now?"; do say "No problem, take your time."; done
  ok "Subscription: yes"
fi

# ---------------------------------------------------------------------------------------------------------------
title "Step 2 of 6: your project"
mkdir -p "$SF_PROJECTS" "$SF_TOOLS"; chmod 700 "$SF_HOME"
say "Give your project a name. It becomes the command you type to work with the crew,"
say "for example a project called 'Bloom' gives you ${B}bloom discuss${N}, ${B}bloom plan${N} and ${B}bloom status${N}."
while :; do
  NAME="$(ask "Project name")"
  [ -n "$NAME" ] || continue
  SLUG="$(slugify "$NAME")"
  [ -n "$SLUG" ] || { warn "Use at least one letter."; continue; }
  if [ -f "$SF_PROJECTS/$SLUG.env" ]; then
    . "$SF_PROJECTS/$SLUG.env"
    say "There is already a project '$SLUG' in $WORKSPACE."
    confirm "Carry on setting up that one?" && break || continue
  fi
  if have "$SLUG" && [ "$(command -v "$SLUG")" != "$HOME/.local/bin/$SLUG" ]; then
    warn "Your Mac already has a command called '$SLUG' ($(command -v "$SLUG")). Pick another name."; continue
  fi
  confirm "Your command will be '$SLUG'. OK?" && break
done

if [ -z "${WORKSPACE:-}" ]; then
  cat <<EOF

Now the folder. This is the folder your project lives in, ${B}not${N} a repository itself: your repositories
will sit inside it, next to the crew's files and your notes, like this:

  ~/Projects/$SLUG/            <- this folder
    your-website/              <- a repository
    your-backend/              <- another repository
    notes/                     <- your project notes (open in Obsidian)
    factory/                   <- the crew's scripts and settings

If your code is already on this Mac, give the folder that contains it. Otherwise pick a new one.
EOF
  while :; do
    WORKSPACE="$(ask "Project folder" "$HOME/Projects/$SLUG")"
    WORKSPACE="${WORKSPACE/#\~/$HOME}"
    case "$WORKSPACE" in /*) ;; *) WORKSPACE="$PWD/$WORKSPACE" ;; esac
    if [ -d "$WORKSPACE/.git" ]; then
      warn "That folder is itself a repository. Choose the folder it sits in: $(dirname "$WORKSPACE")"; continue
    fi
    if [ -e "$WORKSPACE" ] && [ ! -d "$WORKSPACE" ]; then
      warn "$WORKSPACE is a file, not a folder. Choose another name."; continue
    fi
    if [ -d "$WORKSPACE" ]; then
      found="$(for d in "$WORKSPACE"/*/; do [ -d "$d.git" ] && basename "$d"; done)"
      if [ -n "$found" ]; then say "Found these repositories in it:"; printf '%s\n' "$found" | sed 's/^/  - /'
      else say "That folder exists and has no repositories in it yet (that's fine: they can be added in part 2)."; fi
      confirm "Use $WORKSPACE?" && break || continue
    fi
    say "$WORKSPACE doesn't exist yet."
    if confirm "Create it?"; then
      mkdir -p "$WORKSPACE" && ok "Created $WORKSPACE" && break
      warn "Could not create $WORKSPACE. Choose another place."
    else say "OK, type the folder again (check the spelling), or a different one."; fi
  done
  printf 'NAME="%s"\nSLUG="%s"\nWORKSPACE="%s"\n' "$NAME" "$SLUG" "$WORKSPACE" >"$SF_PROJECTS/$SLUG.env"
fi
ok "Project: $NAME (command '$SLUG') in $WORKSPACE"

# ---------------------------------------------------------------------------------------------------------------
title "Step 3 of 6: Mac tools"
say "These are installed once for the whole Mac. Anything you already have is left exactly as it is."
if ! xcode-select -p >/dev/null 2>&1; then
  say "Installing Apple's Command Line Tools (they include git). A window opens: click Install and wait."
  why "git keeps every version of your code; GitHub and the crew both use it."
  xcode-select --install 2>/dev/null || true
  until xcode-select -p >/dev/null 2>&1; do pause_for "Wait until the Command Line Tools install has finished"; done
fi
ok "Command Line Tools"

if ! have brew; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)" && break; done
fi
if ! have brew; then
  say "Installing Homebrew, the usual way to install developer tools on a Mac."
  why "the crew needs GitHub's command-line tool and a Python manager, and Homebrew installs and updates them."
  say "It asks for your Mac password. This is the only time; the agents are never given it."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || fail "Homebrew did not install. Run setup.sh again to retry."
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)" && break; done
  grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null || echo "eval \"\$($(command -v brew) shellenv)\"" >>"$HOME/.zprofile"
fi
ok "Homebrew"

for pair in "gh:GitHub's command-line tool, so the crew can open issues and pull requests" \
            "uv:a Python manager; it gives the crew its own Python that never touches any other Python on this Mac" \
            "jq:a small tool for reading GitHub's answers"; do
  t="${pair%%:*}"
  if have "$t"; then ok "$t (already installed: left as it is)"; else
    say "Installing $t: ${pair#*:}."; brew install "$t" >/dev/null || fail "Could not install $t."; ok "$t"
  fi
done

# ---------------------------------------------------------------------------------------------------------------
title "Step 4 of 6: GitHub, as you"
cat <<EOF
You sign in to GitHub once, as yourself, so you can create things only an owner can create (repositories,
the crew's GitHub App). The crew will ${B}not${N} work as you: in part 2 you create a GitHub App, a separate identity
with only the rights you give it, on only the repositories you choose. That keeps your own account safe.
EOF
if gh auth status >/dev/null 2>&1; then ok "GitHub: signed in as $(gh api user --jq .login 2>/dev/null)"
else
  say "A browser window opens. Copy the code shown here, paste it there and approve."
  gh auth login --hostname github.com --git-protocol https --web || fail "GitHub sign-in did not finish. Run setup.sh again."
  ok "GitHub: signed in as $(gh api user --jq .login)"
fi
OWNER_LOGIN="$(gh api user --jq .login)"

if [ -d "$SF_RUNNER/.git" ]; then git -C "$SF_RUNNER" pull -q --ff-only 2>/dev/null; ok "Runner up to date ($SF_RUNNER)"
elif [ "$HERE" != "$SF_RUNNER" ]; then
  if git clone -q "https://github.com/$RUNNER_REPO.git" "$SF_RUNNER" 2>/dev/null; then ok "Runner fetched to $SF_RUNNER"
  else warn "Could not fetch $RUNNER_REPO. Using this copy instead (updates won't work until it can be fetched)."; mkdir -p "$SF_HOME"; cp -R "$HERE" "$SF_RUNNER"; fi
fi

# ---------------------------------------------------------------------------------------------------------------
title "Step 5 of 6: Claude Code"
export PATH="$HOME/.local/bin:$PATH"
if have claude; then ok "Claude Code $(claude --version 2>/dev/null | head -1) (already installed)"
else
  say "Installing Claude Code with Anthropic's own installer. It keeps itself up to date."
  curl -fsSL https://claude.ai/install.sh | bash || fail "Claude Code did not install. Run setup.sh again."
  ok "Claude Code installed"
fi
grep -q '.local/bin' "$HOME/.zprofile" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >>"$HOME/.zprofile"

mkdir -p "$SF_SECRETS"; chmod 700 "$SF_SECRETS"
if [ -s "$SF_SECRETS/claude-oauth-token" ]; then ok "Key for scheduled runs: already saved"
else
  cat <<EOF

The crew's scheduled runs happen while you are away, so they need a key that uses your subscription without you
signing in each time. Claude makes one now: a browser window opens, you approve, and the terminal shows a long
key. ${B}Copy that key${N}; you will paste it straight back here. It is kept in $SF_SECRETS, readable only by
you, and the agents are not allowed to read that folder. It lasts a year.
EOF
  pause_for "Ready?"
  claude setup-token
  printf '%sPaste the key here (it stays hidden), then press Return:%s ' "$B" "$N"
  IFS= read -rs tok </dev/tty; echo
  [ -n "$tok" ] || fail "No key pasted. Run setup.sh again when you are ready."
  umask 077; printf '%s' "$tok" >"$SF_SECRETS/claude-oauth-token"; unset tok
  ok "Key for scheduled runs saved"
fi

# ---------------------------------------------------------------------------------------------------------------
title "Step 6 of 6: hand over to Claude"
bash "$SF_RUNNER/lib/steps/10-workspace.sh" "$SLUG" "$OWNER_LOGIN" || fail "Could not prepare $WORKSPACE."
cat <<EOF

Part 1 is done. Claude opens next, in your project folder. If it asks you to sign in, use your Claude account.

Claude will:
  - ask which repositories this project uses;
  - walk you through creating the crew's GitHub App (about 10 minutes in your browser);
  - install the crew's skills and tools, saying what each is for;
  - set up your notes (and offer Obsidian to read them);
  - then interview you about the project, and plan the first work with you as GitHub issues.

Claude works in ${B}auto mode${N}: it gets on with safe steps by itself and stops to ask you when it needs a
decision. It can never use your Mac password, force-push, or read your keys.
EOF
pause_for "Press Return to open Claude"
cd "$WORKSPACE" && exec claude --permission-mode auto "/factory-setup"
