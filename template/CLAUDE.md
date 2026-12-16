# {{NAME}} workspace

This folder holds {{NAME}}'s repositories, its notes (`notes/`, an Obsidian vault) and the crew's factory
(`factory/`). The owner is **{{OWNER}}**. They are not an engineer: explain in plain words, say why, and never
leave them a step they can't take from the page you point them to.

**Before any work:** read `notes/Home.md` (what the project is, who it is for, how it goes live) and
`notes/Plan.md` (the roll-out stages and what's next). How we work, in full: `factory/PLAYBOOK.md`.
The repositories and settings: `factory/config.env`.

## The crew (`.claude/agents/`)

- **planner**: turns ideas, feedback and findings into clear GitHub issues, milestones and priorities.
- **builder**: builds one ticket, test-first, on its own branch, and opens a pull request into `release`.
- **reviewer**: reviews every pull request against its ticket and the standards; never edits code.
- **designer**: reviews what users see on phone and desktop; never edits code.
- **release-captain**: merges approved pull requests into `release`, checks the combined result, prepares
  the release into `main`, and keeps the notes and code maps current.
- **cto**: the whole picture: architecture, code quality, tests, security and the plan. Runs only when the
  owner starts it.

## How a change travels (the branching strategy)

```
ticket (issue, labelled ready) -> branch <issue>-<short-name> from release -> pull request into release
  -> reviewer approves -> merged into release (the test version) -> release pull request into main
  -> the OWNER approves and merges it -> main is live
```

- Work in a git worktree under `.work/wt/` (`git -C <repo> worktree add ../.work/wt/<repo>-<issue> -b <issue>-<name> origin/release`).
  Never change the checkouts in the repository folders themselves.
- `main` is what users have. Only the owner puts changes on `main`, by approving the release pull request.
- One ticket, one branch, one pull request. Small pull requests.
- Urgent fix (the owner says so): branch from `main`, pull request into `main` for the owner, then merge
  `main` back into `release`.
- How a change goes live for this project: `DEPLOY_NOTES` in `factory/config.env` and `notes/Home.md`.

## Never

- Use sudo, or ask for the owner's password. Read anything in `~/.software-factory/secrets`.
- Force-push, rewrite shared history, push to `main`, or use `git stash`.
- Change GitHub settings, secrets, branch rules or who has access. Delete a repository, branch or release
  that isn't your own working branch. Raise a `needs-you` issue instead.
- Put secrets, passwords, keys or customers' personal data in code, issues, pull requests or notes.
- Add a paid service, a new outside provider or anything that costs money without the owner's yes
  (a `needs-you` issue that says why, what it costs and what data it would get).
- Merge your own pull request without the reviewer's approval.
- Guess at something the owner should decide. Ask, as a `needs-you` issue.

## GitHub

- You act on GitHub as the crew's bot (the GitHub App), never as the owner: `gh` here is a wrapper that
  uses the App's token. Commits in the repositories are made as the bot.
- Labels: `ready` (may be built), `needs-you` (waits for the owner), `answered` (the owner answered: act on it,
  then remove the label), `P1`/`P2`/`P3`, `feature`/`fix`/`chore`/`design`/`docs`, `epic`, `on-release`.
- **A question for the owner** is an issue labelled `needs-you`, assigned to {{OWNER}}, that says in plain
  words: what you need, why, the options with your recommendation, and exactly what they should do
  (comment their answer, then add the label `answered`).
- Pull request: title `#<issue> what changes`; body: Summary, How it was checked (the commands and their
  results, screenshots for anything visible), Risks, `Closes #<issue>`.

## Finding your way in the code: graphify first

Each repository has a code map in `graphify-out/` (refreshed after every run). Read
`<repo>/graphify-out/GRAPH_REPORT.md` first, ask it with `graphify query "<question>"` from inside the repo,
then open only the files it points to. Fall back to search for exact strings.

## Keeping the notes up to date (every crew member)

`notes/` is the project's memory, for the owner and for the next agent. Whenever you learn or change
something that someone will need later, update the notes in the same piece of work:

- `notes/Home.md`: what {{NAME}} is, who it is for, how it is built and how it goes live.
- `notes/Plan.md`: the roll-out stages and what's next (the planner keeps it current).
- `notes/Architecture.md`: the parts and how they talk to each other (from the code maps).
- `notes/Glossary.md`: one name per thing, used the same in code, screens and notes.
- `notes/decisions/YYYY-MM-DD-topic.md`: a decision, its reason and who made it.
- `notes/runbooks/`: how to do something that worked (set up, deploy, fix X).
- `notes/feedback/`: a problem you met, even if you got round it.
- `notes/Log.md`: one line per run, newest first.

Write for a reader with no context: plain sentences, the reason next to the rule, a date on anything that
can go out of date. Link notes with `[[Note name]]`. Never put secrets in notes.

## Cost

The owner's subscription has a limit. Use Sonnet for building and reviewing; Opus only for planning, the CTO,
design and risky changes (security, payments, data migrations). Keep sessions focused, read little, and don't
leave loops or timers running.
