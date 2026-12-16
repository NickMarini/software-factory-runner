# 08 Safety

The crew is powerful: it writes and runs code on your Mac and changes your repositories. This is what keeps
that safe, in layers, and where each layer stops.

## On your Mac

- **Auto mode.** Claude checks every action before it runs and refuses the risky ones (deleting things
  outside the project, sending data somewhere unexpected, and so on). A refused action is reported in the
  summary, never forced through.
- **A hard "never" list** (your project's `.claude/settings.json`), blocked whatever Claude thinks:
  `sudo` and admin commands; force-pushing; pushing to `main`; `git stash`; changing your global git
  settings; deleting or re-configuring repositories; GitHub secrets; reading `~/.software-factory/secrets`,
  `~/.ssh`, your GitHub sign-in and `.env` files; the Mac's keychain.
- **No password.** The agents never get your Mac password, so they can't install system software or change
  system settings.
- **Its own tools.** The crew's Python and Node live in `~/.software-factory/tools` and don't touch yours.

**Where it stops:** the crew runs as *you* on your Mac, so in principle a program it runs could read your
files. The rules above block the obvious routes, and auto mode watches for the rest, but they aren't a
locked vault. So: keep the project folder for the project, keep other secrets out of it, and don't run the
crew on a Mac holding things you couldn't afford to have read. For more separation, use a separate macOS
user account just for the crew.

## On GitHub

- **Its own identity**, the GitHub App: only the rights listed in [04](04-github-app.md), only on your
  project's repositories, with keys that last an hour. Every action shows as the bot.
- **Your account isn't used.** The crew's `gh` always uses the App. If you like, sign out of GitHub on the
  command line after the setup (`gh auth logout`) and sign in again only when you need to create something as yourself.
- **`main` is protected** by a ruleset (needs GitHub Pro for private repositories; see [04](04-github-app.md)):
  nothing reaches it without your approval, and the bot can't approve its own pull requests.
- **The brief** needs *your* `approved` label: the crew can't start its own run.

**Where it stops:** within its repositories, the bot can write code, merge into `release` and create issues.
That's its job. A bad change can reach `release` (the test version), which is why `main` is yours.

## Your Claude subscription

The key for scheduled runs (made in part 1) lets the crew use your subscription while you're away. It's
kept in the secrets folder, lasts a year, and only works for Claude Code. If you think it has leaked: delete
`~/.software-factory/secrets/claude-oauth-token`, sign out of your other sessions in your claude.ai account
settings, and run `setup.sh` again for a new key.

## If something looks wrong

`bloom pause` stops the scheduled runs. Uninstalling the GitHub App (see [04](04-github-app.md)) cuts all
GitHub access at once. Then ask in `bloom discuss` what happened: the logs are in `.runs/logs/`.
