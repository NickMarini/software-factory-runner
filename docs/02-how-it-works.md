# 02 How it works

## The crew

Each crew member is a Claude agent with one job and its own written instructions (in your project's
`.claude/agents/` folder; you can read them).

| Who | What they do | Model |
|---|---|---|
| **Planner** | Turns your ideas, bug reports and the crew's findings into clear tickets (GitHub issues), grouped into roll-out stages, in priority order | Opus |
| **Builder** | Builds one ticket at a time: writes a test that shows what's missing, makes it pass, runs every check, opens a pull request | Sonnet (Opus for risky work) |
| **Reviewer** | Checks every pull request against its ticket, runs the tests, looks for bugs and security problems. Never edits code. Optionally with its own GitHub identity (real approvals) or a Copilot second opinion: your choice at setup | Sonnet |
| **Designer** | Checks anything users see, on phone and desktop, with awkward data. Never edits code | Sonnet |
| **Release captain** | Merges reviewed work into the test version, checks it all still works, prepares the release for you, keeps the notes current | Sonnet |
| **CTO** | Steps back and looks at everything: architecture, code health, tests, security, and whether the plan leads to your goals. Only when you start it | Opus |
| **You** | Decide what's built and when, approve each day's plan, answer questions, and approve every release | |

**Sonnet and Opus** are Claude models. Sonnet is quick and economical, so it does the building. Opus is the
deeper thinker, so it plans, reviews the whole picture and talks things through with you. Opus uses your
subscription's allowance faster, so it's kept for that.

## Your commands

Your project's command is its short name (here `bloom`). Type it on its own for the full list.

| Command | What happens |
|---|---|
| `bloom discuss` | Talk it over. Claude reads today's situation, gives you a short briefing, and waits for your questions. It builds nothing unless you ask |
| `bloom plan` | A planning session: where things stand, what's next, turned into tickets you put in order |
| `bloom kickoff` | The first session: the interview, the notes, the first plan |
| `bloom design` | A design review: real screens, a few mock-ups to choose from, decisions written down and turned into tickets |
| `bloom cto` | The CTO reviews everything in the background (an hour or more) and writes a report into your notes |
| `bloom cto discuss` | Talk to the CTO about architecture, quality and big decisions |
| `bloom brief` | Raise the plan for the next run day now |
| `bloom show-plan` | Show which tickets the next few runs will build |
| `bloom status` | Is it scheduled, paused, running? What happened last? |
| `bloom pause` / `bloom unpause` | Skip the scheduled runs for a while (a busy week, a usage limit) |
| `bloom schedule 09:00 1-5` | Run at 9:00 on weekdays (1 = Monday ... 7 = Sunday) |
| `bloom release` | Prepare the release pull request (the run does this too) |
| `bloom doctor` | Check everything is in place, and say how to fix what isn't |
| `bloom update` | Get the newest version of the runner (your notes and settings stay as they are) |

## Branches and releases, in plain words

Think of your code as a document with three kinds of copy:

- **`main`** is what your users have: the live version.
- **`release`** is the test version: everything the crew has finished and checked, waiting for you to try
  it and say "go live".
- **A ticket branch** (like `12-signup-email`) is a draft for one ticket. Each ticket gets its own, so work
  on one never gets tangled with another.

```
ticket ──▶ its own branch ──▶ pull request ──▶ reviewed ──▶ merged into release (test version)
                                                                  │
                         you try it, approve the release pull request
                                                                  ▼
                                                         main (live)
```

A **pull request** is a proposal: "here's a change, here's how it was checked, please merge it". The crew's
reviewer checks every one before it reaches `release`. Only you approve the one from `release` into `main`,
and GitHub enforces that (see [04](04-github-app.md)).

**If something goes wrong after a release:** open the release pull request on GitHub and press **Revert**.
That puts `main` back as it was. The crew then fixes the problem on `release`.

**Urgent fixes:** tell the crew it's urgent (`bloom discuss`); it makes a fix straight against `main` for
you to approve, then brings `release` up to date.

## Roll-out stages (milestones)

The plan ships something small and useful first, then adds one usable stage at a time. On GitHub these are
**milestones**, each with a due date: for example `MVP`, then `Beta`, then `Feature: invoices`. The crew
builds an earlier stage before a later one, then by priority (`P1` first), fixes before features.
To change the order, change priorities or milestone dates on GitHub, or just say so in `bloom plan`.

## Where things are on your Mac

```
~/Projects/bloom/                 your project folder
  CLAUDE.md                       the rules every crew member reads
  your-repo/ ...                  your repositories
  notes/                          the project's memory (open it in Obsidian)
  factory/config.env              the settings: repositories, schedule, models
  factory/PLAYBOOK.md             how the crew works, in detail
  .claude/agents/, .claude/skills/  the crew and its skills
  .runs/                          logs and briefings
~/.software-factory/              shared by all your projects: the runner, the crew's tools, the keys
```
